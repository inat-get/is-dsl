module IS; end

module IS::DSL

  def attach_to mod, nm = self.name
    mod.const_set nm, shadow
  end

  alias_method :>>, :attach_to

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
  end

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
  end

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
  end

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

  def encapsulate_all src
    encapsulate_constants src
    encapsulate_methods src
  end

  def encapsulate_constants src
    list = if Module === src
      src.constants false
    else
      src.class.constants false
    end
    encapsulate src, *list unless list.nil? || list.empty?
  end

  def encapsulate_methods src
    list = src.singleton_methods false
    encapsulate src, *list unless list.nil? || list.empty?
  end

  def shadow_encapsulate_all src
    shadow_encapsulate_constants src
    shadow_encapsulate_methods src
  end

  def shadow_encapsulate_constants src
    list = if Module === src
      src.constants false
    else
      src.class.constants false
    end
    shadow_encapsulate src, *list unless list.nil? || list.empty?
  end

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

