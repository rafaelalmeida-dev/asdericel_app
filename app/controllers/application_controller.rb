class ApplicationController < ActionController::Base
  before_action :authorize_system_access!, unless: :devise_controller?
  helper_method :system_access?
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  include Pagy::Backend

  private

  def authorize_system_access!
    authenticate_user!
    head :forbidden unless system_access?(controller_name)
  end

  def system_access?(area)
    current_user&.can_access_area?(area)
  end
end
