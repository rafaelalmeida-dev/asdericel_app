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
    @vinculo = Vinculo.new(vinculo_params)

    if @vinculo.save
      redirect_to vinculos_path, notice: "Vínculo criado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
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
    params.require(:vinculo).permit(
      :pessoa_id, :modalidade_id, :categoria_id, :funcao_id, :data_inicio, :data_fim, :ativo
    )
  end
end
