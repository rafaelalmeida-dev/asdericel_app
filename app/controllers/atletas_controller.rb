class AtletasController < ApplicationController
  include ActiveStorage::SetCurrent

  before_action :set_atleta, only: %i[show edit update destroy ficha ficha_assinada]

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
    expires_now
    @vinculos = Vinculo.includes(:modalidade, :categoria, :funcao)
      .where(pessoa_id: @atleta.pessoa_id)
    @ficha = FichaAtleta.new(@atleta, @vinculos)
    respond_to do |format|
      format.html { render :ficha, layout: false }
      format.pdf do
        send_data @ficha.pdf, filename: "ficha-atleta-#{@atleta.id}.pdf",
          type: "application/pdf", disposition: "attachment"
      end
    end
  end

  def ficha_assinada
    return head :not_found unless @atleta.ficha_assinada.attached?

    expires_now
    redirect_to @atleta.ficha_assinada.blob.url(expires_in: 5.minutes, disposition: :attachment), allow_other_host: true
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
    params.require(:atleta).permit(*permitted.map(&:to_sym), :ficha_assinada,
      pessoa_attributes: %i[id nome nomesocial sexo_id estado_civil_id mae pai datanascimento cpf cinrg
        orgaoemissor dataexpedicao passaporte],
      atleta_federacoes_attributes: %i[id federacao_id numero _destroy])
  end
end
