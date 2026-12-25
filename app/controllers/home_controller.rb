class HomeController < ApplicationController
    skip_before_action :authorize_system_access!
    layout "application_externa"

    def index
    end
end
