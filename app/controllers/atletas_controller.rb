class AtletasController < ApplicationController
  include FichasCadastrais

  before_action :set_atleta, only: %i[show edit update destroy ficha ficha_assinada anexo]

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Atletas", :atletas_path

  def index
    @q = Atleta.ransack(params[:q])
    @pagy, @atletas = pagy(@q.result.includes(:pessoa).order(:id))
  end

  def show
    add_breadcrumb @atleta.id, atleta_path(@atleta)
  end

  def new
    @atleta = Atleta.new
    @federacoes = Federacao.all
    @atleta.build_pessoa
    add_breadcrumb t("common.actions.new"), new_atleta_path
  end

  def edit
    add_breadcrumb @atleta.id, atleta_path(@atleta)
    add_breadcrumb t("common.actions.edit"), edit_atleta_path(@atleta)
  end

  def create
    @atleta = Atleta.new(atleta_params)
    if @atleta.save
      redirect_to atletas_path, notice: t("messages.created_successfully")
    else
      @federacoes = Federacao.all
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @atleta.update(atleta_params)
      redirect_to atletas_path, notice: t("messages.updated_successfully")
    else
      @federacoes = Federacao.all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @atleta.destroy
      redirect_to atletas_url, notice: t("messages.deleted_successfully")
    else
      redirect_to atletas_url, alert: t("messages.delete_failed_due_to_dependencies")
    end
  end

  def ficha
    renderizar_ficha(@atleta)
  end

  def ficha_assinada
    enviar_anexo(@atleta, "ficha_assinada")
  end

  def anexo
    enviar_anexo(@atleta, params[:campo])
  end

  private

  def set_atleta
    @atleta = Atleta.includes(atleta_federacoes: :federacao).find_by(id: params[:id])
    @federacoes = Federacao.all
    redirect_to atletas_path, alert: t("messages.not_found") unless @atleta
  end

  def atleta_params
    unpermitted = %w[id deleted_at created_by updated_by]
    permitted = Atleta.column_names.reject { |col| unpermitted.include?(col) }
    atributos = params.require(:atleta).permit(*permitted.map(&:to_sym), *AnexosCadastrais::CAMPOS.keys,
      pessoa_attributes: %i[id nome nomesocial nomeconhecido sexo_id estado_civil_id mae pai datanascimento cpf cinrg
        orgaoemissor dataexpedicao passaporte],
      atleta_federacoes_attributes: %i[id federacao_id numero _destroy])
    manter_apenas_arquivos_enviados(atributos)
  end
end
