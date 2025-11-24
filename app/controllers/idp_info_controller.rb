class IdpInfoController < ApplicationController
  before_action :require_login

  def index
    @base_url = "http://localhost:13001"
    @metadata_url = "#{@base_url}/saml/metadata"
    @login_url = "#{@base_url}/saml/auth"
    @certificate = SamlIdp.config.x509_certificate
  end

  def download_certificate
    certificate = SamlIdp.config.x509_certificate

    send_data certificate,
              filename: "idp_certificate.pem",
              type: "application/x-pem-file",
              disposition: "attachment"
  end
end
