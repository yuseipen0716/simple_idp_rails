class ServiceProvidersController < ApplicationController
  before_action :require_login
  before_action :set_service_provider, only: [ :edit, :update, :destroy ]

  def index
    @service_providers = ServiceProvider.all
  end

  def new
    @service_provider = ServiceProvider.new
  end

  def create
    @service_provider = ServiceProvider.new(service_provider_params)
    if @service_provider.save
      redirect_to service_providers_path, notice: "SPを登録しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @service_provider.update(service_provider_params)
      redirect_to service_providers_path, notice: "SPを更新しました"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @service_provider.destroy
    redirect_to service_providers_path, notice: "SPを削除しました"
  end

  private

  def set_service_provider
    @service_provider = ServiceProvider.find(params[:id])
  end

  def service_provider_params
    params.require(:service_provider).permit(:name, :issuer, :acs_url, :slo_url, :metadata_url)
  end
end
