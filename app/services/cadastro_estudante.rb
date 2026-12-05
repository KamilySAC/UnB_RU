# Recebe matrícula, nome, senha e confirmação; cria a conta se as regras forem respeitadas.
class CadastroEstudante
  # Algum campo obrigatório ficou vazio.
  MSG_CAMPOS_OBRIGATORIOS = "Todos os campos devem ser preenchidos".freeze
  # Senha e confirmação não conferem.
  MSG_SENHAS_DIFERENTES   = "As senhas não são iguais".freeze
  # A matrícula já pertence a outra conta.
  MSG_MATRICULA_EXISTENTE = "Matrícula já cadastrada".freeze
  # A senha passa do limite aceito pelo bcrypt.
  MSG_SENHA_MUITO_LONGA   = "A senha deve ter no máximo 72 caracteres".freeze
  # Conta criada.
  MSG_SUCESSO             = "Cadastro realizado com sucesso! Sua conta foi criada.".freeze

  # Tamanho máximo da senha, em bytes.
  LIMITE_BYTES_SENHA = 72

  # Estudante criado (ou +nil+), lista de erros e os dados digitados.
  attr_reader :estudante, :erros, :matricula, :nome

  # Prepara os dados do cadastro.
  #
  # Argumentos:: +matricula+, +nome+, +senha+ e +confirmacao_senha+ (String ou +nil+).
  # Retorno:: uma nova instância de CadastroEstudante.
  # Efeitos colaterais:: nenhum no banco; remove espaços das pontas da matrícula e do nome.
  def initialize(matricula:, nome:, senha:, confirmacao_senha:)
    @matricula = matricula.to_s.strip
    @nome = nome.to_s.strip
    @senha = senha.to_s
    @confirmacao_senha = confirmacao_senha.to_s
    @erros = []
    @estudante = nil
  end

  # Valida os dados e cria a conta.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ se a conta foi criada; +false+ se houve erro de validação ou de gravação.
  # Efeitos colaterais:: preenche +erros+ e, em caso de sucesso, grava um estudante no banco.
  def call
    @erros = validar
    return false if @erros.any?

    criar_estudante
  end

  # Informa se o cadastro terminou com sucesso.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ se há estudante criado e nenhum erro; +false+ caso contrário.
  # Efeitos colaterais:: nenhum.
  def sucesso?
    @estudante.present? && @erros.empty?
  end

  private

  # Aplica as regras do cadastro.
  #
  # Argumentos:: nenhum.
  # Retorno:: lista de mensagens de erro (vazia se tudo estiver certo). Com campo vazio,
  #           retorna apenas MSG_CAMPOS_OBRIGATORIOS.
  # Efeitos colaterais:: apenas consulta o banco.
  def validar
    # campo vazio: nenhuma outra verificação faz sentido, a conta não é criada
    return [ MSG_CAMPOS_OBRIGATORIOS ] if campo_vazio?

    erros = []
    erros << MSG_SENHAS_DIFERENTES if @senha != @confirmacao_senha
    erros << MSG_SENHA_MUITO_LONGA if @senha.bytesize > LIMITE_BYTES_SENHA
    erros << MSG_MATRICULA_EXISTENTE if Estudante.exists?(matricula: @matricula)
    erros
  end

  # Verifica se algum campo obrigatório está em branco.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def campo_vazio?
    [ @matricula, @nome, @senha, @confirmacao_senha ].any?(&:blank?)
  end

  # Grava o novo estudante.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ se gravou; +false+ se o model recusou os dados ou se a matrícula foi
  #           cadastrada por outra requisição ao mesmo tempo.
  # Efeitos colaterais:: insere um registro no banco e atualiza +estudante+ e +erros+.
  def criar_estudante
    @estudante = Estudante.new(
      matricula: @matricula,
      nome: @nome,
      password: @senha,
      password_confirmation: @confirmacao_senha
    )

    if @estudante.save
      true
    else
      @erros = @estudante.errors.full_messages
      @estudante = nil
      false
    end
  rescue ActiveRecord::RecordNotUnique
    @erros = [ MSG_MATRICULA_EXISTENTE ]
    @estudante = nil
    false
  end
end
