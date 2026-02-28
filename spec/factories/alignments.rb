FactoryBot.define do
  factory :alignment do
    association :document_from, factory: :document, lang: "en"
    association :document_to, factory: :document, lang: "zh"
    lang_from { "en" }
    lang_to { "zh" }
    name { "Test alignment" }
    model_info { "bertalign" }
    metadata { {} }
  end
end
