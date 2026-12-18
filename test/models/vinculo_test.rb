require "test_helper"

class VinculoTest < ActiveSupport::TestCase
  test "data fim não pode ser anterior à data inicio" do
    vinculo = Vinculo.new(
      data_inicio: Date.current,
      data_fim: 1.day.ago.to_date
    )

    vinculo.valid?

    assert_includes vinculo.errors[:data_fim], "não pode ser anterior à data de início"
  end
end
