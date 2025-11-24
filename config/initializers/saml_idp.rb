# SAML IdP Configuration
SamlIdp.configure do |config|
  # Base SAML location (これがIssuer/Entity IDとして使用される)
  config.base_saml_location = "http://localhost:13001/saml/metadata"

  # X.509 certificate and private key
  config.x509_certificate = File.read(Rails.root.join("config", "certs", "idp_certificate.pem"))
  config.secret_key = File.read(Rails.root.join("config", "certs", "idp_private_key.pem"))

  # Organization information
  config.organization_name = "Simple IdP"
  config.organization_url = "http://localhost:13001"

  # Technical contact
  config.technical_contact.company = "Simple IdP"
  config.technical_contact.given_name = "Technical Support"
  config.technical_contact.sur_name = ""
  config.technical_contact.email_address = "tech@example.com"
  config.technical_contact.telephone_number = ""

  # Name ID format
  config.name_id.formats = {
    email_address: -> (principal) { principal.email },
    transient: -> (principal) { principal.id },
    persistent: -> (principal) { principal.id }
  }

  # Attribute statements (optional)
  # config.attributes = {}

  # Session expiry (default: 3 hours)
  config.session_expiry = 3.hours.to_i
end
