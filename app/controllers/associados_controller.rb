class AssociadosController < ApplicationController
  include FichasCadastrais

  before_action :set_associado, only: %i[show edit update destroy inativar ficha anexo]

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Associados", :associados_path

  def index
    @q = Associado.ransack(params[:q])
    @pagy, @associados = pagy(@q.result.includes(:pessoa))
  end

  def show
    add_breadcrumb @associado.pessoa.nome, associado_path(@associado)
  end

  def new
    @associado = Associado.new
    @associado.build_pessoa
    add_breadcrumb t("common.actions.new"), new_associado_path
  end

  def edit
    add_breadcrumb @associado.celular, associado_path(@associado)
    add_breadcrumb t("common.actions.edit"), edit_associado_path(@associado)
  end

  def create
    @associado = Associado.new(associado_params)
    @associado.build_pessoa unless @associado.pessoa

    if @associado.save
      redirect_to associados_path, notice: t("messages.created_successfully")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @associado.update(associado_params)
      redirect_to associados_path, notice: t("messages.updated_successfully"), status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def inativar
    if @associado.inativar
      redirect_to associados_url, notice: "Associado inativado.", status: :see_other
    else
      redirect_to associados_url, alert: "Não foi possível inativar o associado.", status: :see_other
    end
  end
  alias_method :destroy, :inativar

  def ficha
    renderizar_ficha(@associado)
  end

  def anexo
    enviar_anexo(@associado, params[:campo])
  end

  private

  def set_associado
    @associado = Associado.find_by(id: params[:id])
    redirect_to associados_path, alert: t("messages.not_found") unless @associado
  end

  def associado_params
    dados = params[:associado]
    return {} unless dados.is_a?(ActionController::Parameters)

    unpermitted = %w[id deleted_at created_by updated_by]
    permitted = Associado.column_names.reject { |col| unpermitted.include?(col) }
    atributos = dados.permit(*permitted.map(&:to_sym), *AnexosCadastrais::CAMPOS.keys,
      pessoa_attributes: %i[id nome nomesocial nomeconhecido pai mae cpf datanascimento sexo_id estado_civil_id
        cinrg orgaoemissor dataexpedicao passaporte])
    manter_apenas_arquivos_enviados(atributos)
  end
end
