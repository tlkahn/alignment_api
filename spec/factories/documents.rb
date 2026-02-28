FactoryBot.define do
  factory :document do
    lang { "en" }
    name { Faker::File.file_name(ext: "txt") }
    raw_content { Faker::Lorem.paragraphs(number: 3).join("\n\n") }
  end
end
