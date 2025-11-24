class SessionsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(email: params[:email])
    if user&.authenticate(params[:password])
      session[:user_id] = user.id

      # SAMLリクエストが保存されている場合はSAML認証フローに戻る
      if session[:saml_request_params].present?
        saml_params = session.delete(:saml_request_params)
        redirect_to saml_auth_path(saml_params), allow_other_host: false
      else
        redirect_to root_path, notice: "ログインしました"
      end
    else
      flash.now[:alert] = "メールアドレスまたはパスワードが正しくありません"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session[:user_id] = nil
    redirect_to sign_in_path, notice: "ログアウトしました"
  end
end
