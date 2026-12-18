namespace :dev do
  desc "Resetar a senha de uma conta no banco de desenvolvimento"
  task :reset_password, [:email] => :environment do |_task, args|
    abort "Use somente em desenvolvimento" unless Rails.env.development?
    abort "Informe o e-mail: rails dev:reset_password[email@exemplo.com]" if args[:email].blank?

    user = User.find_by(email: args[:email])
    abort "Usuário não encontrado" unless user

    require "securerandom"
    temporary_password = "Tmp#{SecureRandom.urlsafe_base64(12)}!"
    user.update!(password: temporary_password, password_confirmation: temporary_password)

    puts "Senha temporária criada para #{user.email}:"
    puts temporary_password
  end
end
