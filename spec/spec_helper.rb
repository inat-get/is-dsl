# require 'math'
require "simplecov"
SimpleCov.start

require_relative "../lib/is-dsl"

RSpec.configure do |config|
  config.order = :random
  config.disable_monkey_patching!
end

module TestLib

  module Static

    ST = 42

    class << self

      def simple_get
        ST
      end

      def simple_add num
        ST + num
      end

    end

  end

  class LazySingleton

    def lazy_add num
      TL::ST + num
    end

    def lazy_mul num
      LT::ST * num
    end

    class << self

      def instance
        @instance ||= new
      end

      private :new

    end

  end

  class Normal

    def check
      TL::ST
    end

    def self.normal_name
      :NORMAL
    end

  end

end

module TL

  extend IS::DSL

  attach_to TestLib
  attach_to TestLib::LazySingleton, :LT

  encapsulate TestLib::Static, :ST, :simple_get => :get, :simple_add => :add

  shadow_encapsulate TestLib::Static, :ST => :TS

  lazy_encapsulate :lazy_add, :lazy_mul do
    TestLib::LazySingleton::instance
  end

  encapsulate TestLib::Normal, :normal_name, :new => :create_normal
  encapsulate TestLib, :Normal => :Object

  shadow_encapsulate Math, :PI, :sin, :tan => :tg

  self >> TestLib::Normal

end

