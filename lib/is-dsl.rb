module IS; end

module IS::DSL

  def attach_to mod, nm = self.name
    mod.const_set nm, shadow
  end

  def encapsulate src, *names, **aliases
    names.each do |nm|
      if nm[0] >= 'A' && nm[0] <= 'Z'
        value = fetch_const src, nm
        const_set nm, value
        shadow.const_set nm, value
      else
        m = src.method nm
        define_method nm do |...|
          m.call(...)
        end
        module_function nm
        shadow.define_method nm do |...|
          m.call(...)
        end
        shadow.module_function nm
      end
    end
    aliases.each do |nm, als|
      if nm[0] >= 'A' && nm[0] <= 'Z'
        value = fetch_const src, nm
        const_set als, value
        shadow.const_set als, value
      else
        m = src.method nm
        define_method als do |...|
          m.call(...)
        end
        module_function als
        shadow.define_method als do |...|
          m.call(...)
        end
        shadow.module_function als
      end
    end
  end

  def shadow_encapsulate src, *names, **aliases
    names.each do |nm|
      if nm[0] >= 'A' && nm[0] <= 'Z'
        value = fetch_const src, nm
        shadow.const_set nm, value
      else
        m = src.method nm
        shadow.define_method nm do |...|
          m.call(...)
        end
        shadow.module_function nm
      end
    end
    aliases.each do |nm, als|
      if nm[0] >= 'A' && nm[0] <= 'Z'
        value = fetch_const src, nm
        shadow.const_set als, value
      else
        m = src.method nm
        shadow.define_method als do |...|
          m.call(...)
        end
        shadow.module_function als
      end
    end
  end

  def lazy_encapsulate *names, **aliases, &block
    names.each do |nm|
      define_method nm do |...|
        o = block.call
        m = o.method nm
        m.call(...)
      end
      module_function nm
      shadow.define_method nm do |...|
        o = block.call
        m = o.method nm
        m.call(...)
      end
      shadow.module_function nm
    end
    aliases.each do |nm, als|
      define_method als do |...|
        o = block.call
        m = o.method nm
        m.call(...)
      end
      module_function als
      shadow.define_method als do |...|
        o = block.call
        m = o.method nm
        m.call(...)
      end
      shadow.module_function als
    end
  end

  def shadow_lazy_encapsulate *names, **aliases, &block
    names.each do |nm|
      shadow.define_method nm do |...|
        o = block.call
        m = o.method nm
        m.call(...)
      end
      shadow.module_function nm
    end
    aliases.each do |nm, als|
      shadow.define_method als do |...|
        o = block.call
        m = o.method nm
        m.call(...)
      end
      shadow.module_function als
    end
  end

  private

  def shadow
    if const_defined?(:SHADOW, false)
      const_get :SHADOW
    else
      value = Module::new
      const_set :SHADOW, value
      value.set_temporary_name "[shadow of #{name}]"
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

end

