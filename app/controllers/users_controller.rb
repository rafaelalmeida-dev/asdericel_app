class UsersController < ApplicationController
  before_action :set_user, only: [ :edit, :update, :destroy ]
  add_breadcrumb "Home", :root_path
  add_breadcrumb "Usuário", :users_path

  def index
    @q = User.ransack(params[:q])
    @pagy, @users = pagy(@q.result(distinct: true))
  end

  # GET /users/:id/edit
  def edit
  end
  def show
    @user = User.find(params[:id])
  end

  # PATCH/PUT /users/:id
  def update
    if @user.update(user_params)
      redirect_to users_path, notice: 'Usuário atualizado com sucesso.'
    else
      render :edit
    end
  end

  # DELETE /users/:id
  def destroy
    unless @user.destroy
      return redirect_to users_path, alert: t("messages.delete_failed_due_to_dependencies"), status: :see_other
    end

    if @user == current_user
      sign_out(@user)
      redirect_to new_user_session_path, notice: "Sua conta foi inativada.", status: :see_other
    else
      redirect_to users_path, notice: "Usuário inativado.", status: :see_other
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:nome, :email, :role_id, :password, :password_confirmation).tap do |user_params|
      user_params.delete(:password) if user_params[:password].blank?
      user_params.delete(:password_confirmation) if user_params[:password].blank?
    end
  end
end
