class VinculosController < ApplicationController
  before_action :set_vinculo, only: %i[show edit update destroy]

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Gerenciamento de Vínculos", :vinculos_path

  def index
    @q = Vinculo.ransack(params[:q])
    @pagy, @vinculos = pagy(@q.result(distinct: true).includes(
      :pessoa, :modalidade, :categoria, :funcao
    ))
  end

  def show
  end

  def new
    @vinculo = Vinculo.new(ativo: true)
  end

  def edit
  end

  def create
    atributos = vinculo_params
    @modalidade_ids = Array(atributos.delete(:modalidade_ids)).compact_blank.uniq
    @vinculo = Vinculo.new(atributos)
    @vinculo.modalidade_id = @modalidade_ids.first if @modalidade_ids.any?

    Vinculo.transaction do
      @vinculo.save!
      @modalidade_ids.drop(1).each do |modalidade_id|
        Vinculo.create!(atributos.merge(modalidade_id: modalidade_id))
      end
    end
    redirect_to vinculos_path, notice: @modalidade_ids.many? ? "Vínculos criados com sucesso." : "Vínculo criado com sucesso."
  rescue ActiveRecord::RecordInvalid => e
    @vinculo.errors.merge!(e.record.errors) unless e.record.equal?(@vinculo)
    render :new, status: :unprocessable_entity
  end

  def update
    if @vinculo.update(vinculo_params)
      redirect_to vinculos_path, notice: "Vínculo atualizado com sucesso.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @vinculo.update(ativo: false)
      redirect_to vinculos_path, notice: "Vínculo desativado com sucesso.", status: :see_other
    else
      redirect_to edit_vinculo_path(@vinculo), alert: @vinculo.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  def set_vinculo
    @vinculo = Vinculo.find(params[:id])
  end

  def vinculo_params
    campos = %i[pessoa_id modalidade_id categoria_id funcao_id data_inicio data_fim ativo]
    campos << { modalidade_ids: [] } if action_name == "create"
    params.require(:vinculo).permit(*campos)
  end
end
