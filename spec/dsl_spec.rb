require_relative 'spec_helper'

RSpec.describe IS::DSL do

  it "constant" do
    expect(TL::ST).to eq(42)
    expect(TL::Object).to eq(TestLib::Normal)
  end

  it "attachments" do
    expect(TestLib::TL::ST).to eq(42)
    expect(TestLib::LazySingleton::LT::ST).to eq(42)
    expect(TestLib::TL::TS).to eq(42)
    expect(TestLib::Normal::TL).to eq(TestLib::TL)
  end

  it "methods" do
    expect(TL::get).to eq(42)
    expect(TL::add(2)).to eq(44)
    expect(TL::lazy_add(2)).to eq(44)
    expect(TL::lazy_mul(2)).to eq(84)
    expect(TL::normal_name).to eq(:NORMAL)
  end

  it "with new" do
    expect(TL::create_normal.check).to eq(42)
  end

  it "check math" do
    expect(TestLib::TL::PI).to eq(Math::PI)
    expect(TestLib::TL::sin(1)).to eq(Math::sin(1))
    expect(TestLib::TL::tg(1)).to eq(Math::tan(1))
  end

end
