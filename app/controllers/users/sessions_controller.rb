class Users::SessionsController < Devise::SessionsController
  layout "auth", only: [ :new ]
  def new
    super
  end
  
  def after_sign_in_path_for(resource)
    case resource.role&.access_type
    when :admin then dashboard_path
    when :coodtec then atletas_path
    when :externo then noticias_path
    else root_path
    end
  end

  def after_sign_out_path_for(resource)
    root_path
  end

  def create
    identifier = params.dig(:user, :login).presence || params.dig(:user, :cpf).presence

    if identifier.present?
      params[:user][:cpf] = identifier
      params[:user].delete(:login)
    end

    super
  end

  def destroy
    super
  end
end
