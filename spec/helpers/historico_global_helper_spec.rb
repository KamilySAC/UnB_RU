require "rails_helper"

RSpec.describe HistoricoGlobalHelper, type: :helper do
  describe "#formatar_real" do
    it "formata em reais no padrão brasileiro" do
      expect(helper.formatar_real(1234.5)).to eq("R$ 1.234,50")
    end

    it "mostra zero como R$ 0,00" do
      expect(helper.formatar_real(0)).to eq("R$ 0,00")
    end
  end

  describe "#formatar_pontualidade" do
    it "formata a porcentagem com vírgula e uma casa decimal" do
      expect(helper.formatar_pontualidade(87.5)).to eq("87,5%")
    end

    it "mostra traço quando não há acessos (nil)" do
      expect(helper.formatar_pontualidade(nil)).to eq("—")
    end
  end

  describe "#tarifa_cobrada" do
    it "devolve a tarifa quando o acesso foi liberado" do
      acesso = Acesso.new(status_acesso: :liberado, tarifa: 2.5)

      expect(helper.tarifa_cobrada(acesso)).to eq(2.5)
    end

    it "devolve zero quando o acesso foi bloqueado, mesmo com tarifa gravada" do
      acesso = Acesso.new(status_acesso: :bloqueado, tarifa: 2.5)

      expect(helper.tarifa_cobrada(acesso)).to eq(0)
    end

    it "devolve zero quando o acesso foi cancelado" do
      acesso = Acesso.new(status_acesso: :cancelado, tarifa: 2.5)

      expect(helper.tarifa_cobrada(acesso)).to eq(0)
    end
  end
end
