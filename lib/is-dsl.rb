##
# Namespace for IS DSL components.
module IS; end

##
# DSL Facade module for encapsulating methods and constants from external sources.
#
# Provides a clean API for Domain Specific Language (DSL) creation by delegating
# functionality from other modules/classes to the main facade and its private +shadow+ module.
#
# @example 
#   module MyDSL
#     extend IS::DSL
#     encapsulate SomeAPI, :get, :post, new: :create
#   end
#
#   MyDSL.get(url)  # => delegates to SomeAPI.get(url)
module IS::DSL

  ##
  # Attaches the +shadow+ module as a constant to the target module/class.
  #
  # @param mod [Module, Class] target module or class
  # @param nm [String, Symbol] constant name (defaults to {name})
  # @return [self]
  #
  # @example 
  #   module Target; end
  #   module DSL; extend IS::DSL; end
  #   DSL.attach_to Target           # Target::DSL = DSL.shadow
  #   DSL.attach_to Target, :Facade  # Target::Facade = DSL.shadow (alias)
  #   DSL >> Target                  # Target::DSL = DSL.shadow 
  def attach_to mod, nm = self.name
    mod.const_set nm, shadow
  end

  alias_method :>>, :attach_to

  ##
  # Encapsulates constants and methods from +src+ into both main module and +shadow+.
  #
  # @param src [Module, Class, Object] source of methods/constants
  # @param names [Array<String or Symbol>] names of methods/constants to copy
  # @param aliases [Hash{String or Symbol => String or Symbol}] aliases (key=source name, value=new name)
  # @return [self]
  #
  # @see #shadow_encapsulate
  # @see #encapsulate_all
  #
  # @example
  #   encapsulate HTTP, :get, :post, new: :create
  #   self.get(url)     # => HTTP.get(url)
  #   self.create       # => HTTP.new
  def encapsulate src, *names, **aliases
    names.each do |nm|
      if nm[0] >= 'A' && nm[0] <= 'Z'
        value = fetch_const src, nm
        const_set nm, value
        shadow.const_set nm, value
      else
        sym = nm.to_sym
        define_function self, src, sym, sym
        define_function shadow, src, sym, sym
      end
    end
    aliases.each do |nm, als|
      if nm[0] >= 'A' && nm[0] <= 'Z'
        value = fetch_const src, nm
        const_set als, value
        shadow.const_set als, value
      else
        sym = als.to_sym
        define_function self, src, sym, nm
        define_function shadow, src, sym, nm
      end
    end
    self
  end

  ##
  # Encapsulates into +shadow+ module only (not main module).
  #
  # @param (see #encapsulate)
  # @return [self]
  def shadow_encapsulate src, *names, **aliases
    names.each do |nm|
      if nm[0] >= 'A' && nm[0] <= 'Z'
        value = fetch_const src, nm
        shadow.const_set nm, value
      else
        sym = nm.to_sym
        define_function shadow, src, sym, sym
      end
    end
    aliases.each do |nm, als|
      if nm[0] >= 'A' && nm[0] <= 'Z'
        value = fetch_const src, nm
        shadow.const_set als, value
      else
        sym = als.to_sym
        define_function shadow, src, sym, nm
      end
    end
    self
  end

  ##
  # Lazy encapsulates methods with singleton instance pattern.
  #
  # @param names [Array<String or Symbol>] names of methods/constants to copy
  # @param aliases [Hash{String or Symbol => String or Symbol}] aliases (key=source name, value=new name)
  # @yieldreturn [Object] object with methods (called once per method)
  # @return [self]
  #
  # @example
  #   lazy_encapsulate :get_report do
  #     ReportManager.instance  # called ONCE
  #   end
  def lazy_encapsulate *names, **aliases, &block
    names.each do |nm|
      sym = nm.to_sym
      define_lazy_function self, sym, sym, &block
      define_lazy_function shadow, sym, sym, &block
    end
    aliases.each do |nm, als|
      sym = als.to_sym
      define_lazy_function self, sym, nm, &block
      define_lazy_function shadow, sym, nm, &block
    end
    self
  end

  ##
  # Lazy encapsulation into +shadow+ only.
  # @param (see #lazy_encapsulate)
  # @return [self]
  def shadow_lazy_encapsulate *names, **aliases, &block
    names.each do |nm|
      sym = nm.to_sym
      define_lazy_function shadow, sym, sym, &block
    end
    aliases.each do |nm, als|
      sym = als.to_sym
      define_lazy_function shadow, sym, nm, &block
    end
  end

  ##
  # Encapsulates all public constants and singleton methods from source.
  # @param src [Module, Class, Object] source
  # @return [self]
  # @see #encapsulate_constants
  # @see #encapsulate_methods
  def encapsulate_all src
    encapsulate_constants src
    encapsulate_methods src
  end

  ##
  # Encapsulates all public constants.
  # @param src [Module, Class, Object] source
  # @return [self]
  def encapsulate_constants src
    list = if Module === src
      src.constants false
    else
      src.class.constants false
    end
    encapsulate src, *list unless list.nil? || list.empty?
  end

  ##
  # Encapsulates all public singleton methods.
  # @param src [Module, Class, Object] source
  # @return [self]
  def encapsulate_methods src
    list = src.singleton_methods false
    encapsulate src, *list unless list.nil? || list.empty?
  end

  ##
  # Shadow version of +#encapsulate_all+
  # @param (see #encapsulate_all)
  # @return [self]
  def shadow_encapsulate_all src
    shadow_encapsulate_constants src
    shadow_encapsulate_methods src
  end

##
  # Shadow version of +#encapsulate_constants+
  # @param (see #encapsulate_constants)
  # @return [self]
  def shadow_encapsulate_constants src
    list = if Module === src
      src.constants false
    else
      src.class.constants false
    end
    shadow_encapsulate src, *list unless list.nil? || list.empty?
  end

  ##
  # Shadow version of +#encapsulate_methods+
  # @param (see #encapsulate_methods)
  # @return [self]
  def shadow_encapsulate_methods src
    list = src.singleton_methods false
    shadow_encapsulate src, *list unless list.nil? || list.empty?
  end

  private

  def shadow
    if const_defined?(:SHADOW, false)
      const_get :SHADOW
    else
      value = Module::new
      const_set :SHADOW, value
      # value.set_temporary_name "[shadow of #{name}]"
      private_constant :SHADOW
      value
    end
  end

  def fetch_const(src, nm)
    if Module === src
      src.const_get nm
    else
      src.class.const_get nm
    end
  end

  def define_function mod, src, sym, src_name
    m = src.method src_name
    mod.define_method sym do |*args, **kwargs, &blk|
      m.call(*args, **kwargs, &blk)
    end
    mod.send :module_function, sym
  end

  def define_lazy_function mod, sym, src_name, &block
    mod.define_method sym do |*args, **kwargs, &blk|
      @method_objects ||= {}
      @method_objects[sym] ||= block.call
      @method_methods ||= {}
      @method_methods[sym] ||= @method_objects[sym].method src_name
      @method_methods[sym].call(*args, **kwargs, &blk)
    end
    mod.send :module_function, sym
  end

end

