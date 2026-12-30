class ParticipacoesEventosController < ApplicationController
  include ActiveStorage::SetCurrent

  before_action :set_participacao, only: %i[show edit update anexo]
  before_action :expires_now

  def index
    @pagy, @participacoes = pagy(ParticipacaoEvento.includes(:categoria, equipe: :modalidade, evento: :evento_serie).order(id: :desc))
  end

  def show
  end

  def new
    @participacao = ParticipacaoEvento.new(evento_id: params[:evento_id], equipe_id: params[:equipe_id])
    @participacao.categoria = @participacao.equipe&.categoria
  end

  def edit
  end

  def create
    @participacao = ParticipacaoEvento.new
    if salvar_participacao
      redirect_to participacao_evento_path(@participacao), notice: "Participação registrada."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @participacao.with_lock { salvar_participacao }
      redirect_to participacao_evento_path(@participacao), notice: "Participação atualizada.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def anexo
    anexo = @participacao.anexos.find(params[:anexo_id])
    redirect_to anexo.blob.url(expires_in: 5.minutes, disposition: :attachment), allow_other_host: true
  end

  private

  def set_participacao
    @participacao = ParticipacaoEvento.find(params[:id])
  end

  def salvar_participacao
    atributos = params.require(:participacao_evento).permit(:evento_id, :equipe_id, :categoria_id,
      :classificacao, :observacoes, :atualizar_elenco, anexos: [])
    uploads = Array(atributos.delete(:anexos)).compact_blank
    @participacao.assign_attributes(atributos)
    @participacao.anexos = @participacao.anexos.blobs.to_a + uploads if uploads.present?
    @participacao.save
  rescue ActiveRecord::RecordNotUnique
    @participacao.errors.add(:equipe, "já está vinculada a esta edição")
    false
  end
end
