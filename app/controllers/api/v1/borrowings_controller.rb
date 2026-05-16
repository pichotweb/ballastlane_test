# frozen_string_literal: true

module Api
  module V1
    class BorrowingsController < ApplicationController
      before_action :set_borrowing, only: %i[show return]

      def index
        borrowings = policy_scope(Borrowing).includes(:book, :user).order(borrowed_at: :desc)
        render json: borrowings.map { |borrowing| BorrowingSerializer.new(borrowing).as_json }
      end

      def show
        authorize @borrowing
        render json: BorrowingSerializer.new(@borrowing).as_json
      end

      def create
        authorize Borrowing
        result = BorrowingCreator.new(current_user, borrowing_params[:book_id]).call

        if result.success?
          render json: BorrowingSerializer.new(result.borrowing).as_json, status: :created
        else
          render json: { error: result.error }, status: :unprocessable_entity
        end
      end

      def return
        authorize @borrowing
        result = BorrowingReturner.new(@borrowing).call

        if result.success?
          render json: BorrowingSerializer.new(result.borrowing).as_json
        else
          render json: { error: result.error }, status: :unprocessable_entity
        end
      end

      private

      def set_borrowing
        @borrowing = Borrowing.includes(:book, :user).find(params[:id])
      end

      def borrowing_params
        params.require(:borrowing).permit(:book_id)
      end
    end
  end
end
