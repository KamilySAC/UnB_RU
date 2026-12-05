# Funcionário do restaurante que opera ou administra o sistema (fiscal ou administrador).
class Funcionario < ApplicationRecord
  PAPEIS = %w[fiscal administrador].freeze

  # senha criptografada (bcrypt); nunca guardamos a senha em texto
  has_secure_password

  before_validation :normalizar_campos

  validates :nome, presence: true
  validates :matricula_siape, presence: true, uniqueness: true,
            format: { with: /\A\d{7}\z/, message: "deve ter 7 dígitos" }
  # usuário é opcional; precisa ter ao menos uma letra para não se confundir com a matrícula
  validates :usuario, uniqueness: true, allow_nil: true,
            format: { with: /\A(?=.*[a-z])[a-z0-9._-]{3,30}\z/ }
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :papel, inclusion: { in: PAPEIS }

  # Informa se o funcionário é fiscal.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ se o papel for "fiscal", +false+ caso contrário.
  # Efeitos colaterais:: nenhum.
  def fiscal?
    papel == "fiscal"
  end

  # Informa se o funcionário é administrador.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ se o papel for "administrador", +false+ caso contrário.
  # Efeitos colaterais:: nenhum.
  def administrador?
    papel == "administrador"
  end

  # Autentica por matrícula SIAPE ou por usuário.
  #
  # Argumentos:: +identificador+ (matrícula SIAPE ou usuário) e +senha+ (String).
  # Retorno:: o Funcionario se a senha conferir, ou +nil+ (identificador não cadastrado ou senha incorreta).
  # Efeitos colaterais:: consulta o banco. Quando o funcionário não existe, gera um hash de senha à toa
  #                      para o tempo de resposta não revelar se ele existe.
  def self.autenticar(identificador, senha)
    identificador = identificador.to_s.strip
    registro = find_by(matricula_siape: identificador) || find_by(usuario: identificador.downcase)

    if registro
      registro.authenticate(senha.to_s) || nil
    else
      new(password: senha.to_s)
      nil
    end
  end

  private

  # Limpa espaços da matrícula e deixa o usuário em minúsculas (vazio vira +nil+).
  #
  # Argumentos:: nenhum.
  # Retorno:: o valor atribuído a +usuario+.
  # Efeitos colaterais:: altera +matricula_siape+ e +usuario+ antes da validação.
  def normalizar_campos
    self.matricula_siape = matricula_siape.to_s.strip
    self.usuario = usuario.to_s.strip.downcase.presence
  end
end
