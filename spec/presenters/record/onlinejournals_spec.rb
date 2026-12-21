describe Search::Presenters::Record::Onlinejournals::Email do
  let(:record) { create(:catalog_record, bib_fields: [:main_author], holdings: [:electronic]) }
  subject do
    described_class.new(record)
  end
  context "#main_author" do
    it "has a main author" do
      expect(subject.main_author).not_to be(nil)
    end
  end
  context "#holdings" do
    it "has email holdings" do
      expect(subject.holdings.any?).to be(true)
    end
  end
end
describe Search::Presenters::Record::Onlinejournals::EmailHoldings do
  def create_record(*holdings)
    create(:catalog_record, holdings: holdings)
  end
  subject do
    described_class.new(@record)
  end
  context "list" do
    it "only shows the electronic holding of the record" do
      @record = create_record(:physical, :electronic, :alma_digital, :hathi_trust)
      expect(subject.list[0].rows[0][1].text).to eq(@record.holdings.electronic.items[0].note)
    end
  end
  context "#too_many?" do
    it "is never too_many" do
      @record = create_record(:physical, :electronic, :alma_digital, :hathi_trust)
      expect(subject.too_many?).to eq(false)
    end
  end
  context "#any?" do
    it "is true if there are any items in the list" do
      @record = create_record(:physical, :electronic, :alma_digital, :hathi_trust)
      expect(subject.any?).to eq(true)
    end
    it "is false if the list is empty" do
      @record = create_record(:physical, :alma_digital, :hathi_trust)
      expect(subject.any?).to eq(false)
    end
  end
end
