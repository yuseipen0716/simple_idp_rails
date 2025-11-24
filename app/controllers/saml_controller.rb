class SamlController < ApplicationController
  # CSRF保護を無効化（SAMLリクエストはPOSTで来るため）
  skip_before_action :verify_authenticity_token

  def metadata
    # IdPメタデータXMLを生成して返す
    idp_metadata = SamlIdp::MetadataBuilder.new.fresh

    render xml: idp_metadata, content_type: "application/xml"
  end

  def create
    # SSOエンドポイント: SPからのSAML AuthnRequestを処理
    unless logged_in?
      # 未ログインの場合はSAMLRequestを保存してログイン画面へ
      session[:saml_request_params] = request.query_parameters.to_h
      redirect_to sign_in_path, alert: "SAMLログインにはまずログインが必要です"
      return
    end

    # ログイン済みの場合はSAMLレスポンスを生成
    saml_response = build_saml_response(current_user)
    render_saml_response(saml_response)
  end

  private

  def build_saml_response(principal)
    # SAMLレスポンスの構築
    response_id = SecureRandom.uuid
    reference_id = SecureRandom.uuid
    audience_uri = saml_request&.issuer || "default-sp"
    acs_url = saml_request&.acs_url || params[:RelayState]

    SamlIdp::ResponseBuilder.new(
      response_id,
      principal.email, # NameID
      audience_uri,
      acs_url,
      saml_request_id,
      acs_url
    )
  end

  def render_saml_response(response_builder)
    # SAMLレスポンスをエンコードしてHTMLで返す
    response_xml = response_builder.encoded

    render template: "saml_idp/shared/saml_post", layout: false, locals: {
      saml_acs_url: response_builder.acs_url,
      saml_response: response_xml
    }
  end

  def saml_request
    @saml_request ||= if params[:SAMLRequest].present?
      SamlIdp::Request.from_deflated_request(params[:SAMLRequest])
    end
  end

  def saml_request_id
    saml_request&.request_id
  end
end
