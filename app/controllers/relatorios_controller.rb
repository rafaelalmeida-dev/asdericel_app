class RelatoriosController < ApplicationController
  require "csv"

  def index
  end

  def associados
    @q = Associado.ransack(params[:q])
    @associados = @q.result.includes(pessoa: :estado_civil)

    respond_to do |format|
      format.html
      format.csv do
        csv = CSV.generate(headers: true) do |sheet|
          sheet << ["Nome", "CPF", "Tipo de sócio", "WhatsApp", "Estado civil", "Data de cadastro", "Situação"]
          @associados.each do |associado|
            sheet << [
              associado.pessoa.nome,
              associado.pessoa.cpf,
              associado.tipo_socio,
              associado.whatsapp,
              associado.pessoa.estado_civil,
              associado.data_cadastro,
              associado.ativo? ? "Ativo" : "Inativo"
            ]
          end
        end
        send_data csv, filename: "relacao-associados-#{Date.current}.csv",
          type: "text/csv", disposition: "attachment"
      end
    end
  end

  def atletas_tecnicos
    @q = Vinculo.ransack(params[:q])
    @vinculos = @q.result.includes(:pessoa, :modalidade, :categoria, :sexo, :funcao, :federacao)

    respond_to do |format|
      format.html
      format.csv do
        csv = CSV.generate(headers: true) do |sheet|
          sheet << ["Pessoa", "CPF", "Modalidade", "Categoria", "Sexo", "Função", "Federação", "Situação"]
          @vinculos.each do |vinculo|
            sheet << [
              vinculo.pessoa.nome,
              vinculo.pessoa.cpf,
              vinculo.modalidade&.nome,
              vinculo.categoria&.nome,
              vinculo.sexo&.nome,
              vinculo.funcao&.nome,
              vinculo.federacao&.nome,
              vinculo.ativo? ? "Ativo" : "Inativo"
            ]
          end
        end
        send_data csv, filename: "atletas-tecnicos-por-categoria-#{Date.current}.csv",
          type: "text/csv", disposition: "attachment"
      end
    end
  end
end
