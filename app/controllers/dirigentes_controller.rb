class DirigentesController < ApplicationController
  before_action :set_dirigente, only: :show

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Dirigentes", :dirigentes_path

  def index
    @q = Dirigente.ransack(params[:q])
    @pagy, @dirigentes = pagy(@q.result)
  end

  def show
    add_breadcrumb @dirigente.cref, dirigente_path(@dirigente)
  end

  private

  def set_dirigente
    @dirigente = Dirigente.find_by(id: params[:id])
    redirect_to dirigentes_path, alert: t("messages.not_found") unless @dirigente
  end

end
