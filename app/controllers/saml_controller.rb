class SamlController < ApplicationController
  include SamlIdp::Controller

  # CSRF保護を無効化（SAMLリクエストはPOSTで来るため）
  skip_before_action :verify_authenticity_token
  before_action :validate_saml_request, only: [:create]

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
    # ACS URLをDBから取得して、optsとして渡す
    sp = ServiceProvider.find_by(issuer: saml_request.issuer)
    acs_url = sp&.acs_url || saml_request.acs_url

    @saml_response = idp_make_saml_response(current_user, acs_url: acs_url)
    @acs_url = acs_url
    @relay_state = params[:RelayState]

    render template: "saml/post_response", layout: false
  end

  private

  # ユーザー認証を処理するメソッド（SamlIdp::Controllerが呼び出す）
  def idp_authenticate(email, password)
    # このメソッドは通常のログインフローでは使用されないが、
    # SamlIdp::Controllerが期待するため定義
    User.find_by(email: email)&.authenticate(password)
  end

  # SAMLレスポンスを生成
  def idp_make_saml_response(user, opts = {})
    encode_response(user, opts)
  end
end
