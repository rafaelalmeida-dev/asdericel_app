class EquipesController < ApplicationController
  before_action :set_equipe, only: %i[show edit update destroy atletas associar_atletas adicionar_comissao remover_comissao]

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Equipes", :equipes_path

  def index
    @q = Equipe.ransack(params[:q])
    @pagy, @equipes = pagy(@q.result.includes(:modalidade, :categoria).order(:id))
  end

  def show
    add_breadcrumb @equipe.nome, equipe_path(@equipe)
  end

  def new
    @equipe = Equipe.new
    add_breadcrumb t("common.actions.new"), new_equipe_path
  end

  def atletas
    @atletas = Atleta.joins(:pessoa).includes(:pessoa)
      .where.not(id: @equipe.atleta_equipes.where.not(atleta_id: nil).select(:atleta_id)).order("pessoas.nome")
    @atleta_equipes = @equipe.atleta_equipes.includes(atleta: :pessoa)
    @comissoes = @equipe.equipe_comissoes.includes(vinculo: %i[pessoa funcao])
    @participacoes = @equipe.participacoes_eventos.includes(evento: :evento_serie).order(id: :desc)
    @vinculos_disponiveis = @equipe.vinculos_de_comissao
      .where.not(id: @equipe.equipe_comissoes.select(:vinculo_id)).includes(:pessoa, :funcao)
    add_breadcrumb "Atletas e comissão técnica"
  end

  def edit
    add_breadcrumb @equipe.nome, equipe_path(@equipe)
    add_breadcrumb t("common.actions.edit"), edit_equipe_path(@equipe)
  end

  def create
    @equipe = Equipe.new(equipe_params)

    if @equipe.save
      redirect_to equipes_path, notice: t("messages.created_successfully")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def associar_atletas
    atleta = Atleta.find_by(id: params[:atleta_id])

    erro = "Selecione um atleta." unless atleta
    if atleta
      @equipe.with_lock do
        if @equipe.atleta_equipes.exists?(atleta_id: atleta.id)
          erro = "Atleta já associado a esta equipe."
        else
          @atleta_equipe = @equipe.atleta_equipes.create!(atleta: atleta)
        end
      end
    end

    if request.media_type == "application/json" || request.format.json?
      if erro
        render json: { error: erro }, status: :unprocessable_entity
      else
        render json: { success: true, atleta_equipe_id: @atleta_equipe.id }
      end
    else
      redirect_to atletas_equipe_path(@equipe), flash: erro ? { alert: erro } : { notice: "Atleta associado." }, status: :see_other
    end
  end

  def update
    if @equipe.update(equipe_params)
      redirect_to equipes_path, notice: t("messages.updated_successfully"), status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @equipe.destroy
      redirect_to equipes_url, notice: t("messages.deleted_successfully")
    else
      redirect_to equipes_url, alert: t("messages.delete_failed_due_to_dependencies")
    end
  end

  def remover_atleta
    atleta_equipe = if params[:atleta_equipe_id].present?
      AtletaEquipe.find_by(equipe_id: params[:id], id: params[:atleta_equipe_id])
    else
      AtletaEquipe.find_by(id: params[:id])
    end
    return render json: { error: "Registro não encontrado" }, status: :not_found unless atleta_equipe

    atleta_equipe.destroy!
    if params[:atleta_equipe_id].present? && !request.format.json?
      redirect_to atletas_equipe_path(atleta_equipe.equipe_id), notice: "Atleta removido da equipe.", status: :see_other
    else
      render json: { success: true }
    end
  end

  def adicionar_comissao
    membro = @equipe.with_lock do
      registro = @equipe.equipe_comissoes.with_deleted.find_or_initialize_by(vinculo_id: params[:vinculo_id])
      if registro.new_record? || registro.deleted_at?
        registro.update(deleted_at: nil)
      else
        registro.errors.add(:base, "O vínculo já está na comissão técnica.")
      end
      registro
    end
    salvo = membro.persisted? && membro.errors.empty?
    mensagem = salvo ? { notice: "Membro da comissão adicionado." } : { alert: membro.errors.full_messages.to_sentence }
    redirect_to atletas_equipe_path(@equipe), flash: mensagem, status: :see_other
  end

  def remover_comissao
    @equipe.equipe_comissoes.find(params[:comissao_id]).destroy!
    redirect_to atletas_equipe_path(@equipe), notice: "Membro removido da comissão.", status: :see_other
  end

  private

  def set_equipe
    @equipe = Equipe.find_by(id: params[:id])
    redirect_to equipes_path, alert: t("messages.not_found") unless @equipe
  end

  def equipe_params
    campos = %i[nome modalidade_id categoria_id]
    campos << :prefixo_codigo if action_name == "create"
    params.require(:equipe).permit(*campos)
  end
end
