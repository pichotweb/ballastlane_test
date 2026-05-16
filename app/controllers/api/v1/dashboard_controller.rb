# frozen_string_literal: true

module Api
  module V1
    class DashboardController < ApplicationController
      def show
        data = if current_user.librarian?
          LibrarianDashboardQuery.new.call
        else
          MemberDashboardQuery.new(current_user).call
        end

        render json: data
      end
    end
  end
end
