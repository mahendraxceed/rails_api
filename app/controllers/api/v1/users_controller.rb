module Api
  module V1
    class UsersController < ApplicationController
      load_and_authorize_resource except: [:me]

      # GET /api/v1/users
      def index
        @users = User.all
        render json: @users, each_serializer: UserSerializer
      end

      # GET /api/v1/users/:id
      def show
        render json: @user, serializer: UserSerializer
      end

      # GET /api/v1/users/me
      def me
        authorize! :read, current_user
        render json: current_user, serializer: UserSerializer
      end

      # POST /api/v1/users
      def create
        @user = User.new(user_params)

        if @user.save
          render json: @user, serializer: UserSerializer, status: :created
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/users/:id
      def update
        if @user.update(user_params)
          render json: @user, serializer: UserSerializer
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/users/:id
      def destroy
        @user.destroy
        head :no_content
      end

      private

      def user_params
        params.require(:user).permit(:email, :name, :password, :password_confirmation, :role)
      end
    end
  end
end