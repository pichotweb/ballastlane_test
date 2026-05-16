# frozen_string_literal: true

module Api
  module V1
    class BooksController < ApplicationController
      before_action :set_book, only: %i[show update destroy]

      def index
        books = BookSearchQuery.new(Book.all, search_params).call
        books = books.order(:title).includes(:borrowings)
        render json: books.map { |book| BookSerializer.new(book, current_user).as_json }
      end

      def show
        render json: BookSerializer.new(@book, current_user).as_json
      end

      def create
        authorize Book
        book = Book.new(book_params)

        if book.save
          render json: BookSerializer.new(book, current_user).as_json, status: :created
        else
          render json: { errors: book.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize @book

        if @book.update(book_params)
          render json: BookSerializer.new(@book, current_user).as_json
        else
          render json: { errors: @book.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @book

        if @book.destroy
          render json: { message: "Book deleted successfully" }
        else
          render json: { errors: @book.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_book
        @book = Book.find(params[:id])
      end

      def book_params
        params.require(:book).permit(:title, :author, :genre, :isbn, :total_copies)
      end

      def search_params
        params.permit(:search_by, :query)
      end
    end
  end
end
