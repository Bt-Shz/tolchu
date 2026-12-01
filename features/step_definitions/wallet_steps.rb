Then("I should see my prediction on {string} marked {string}") do |question, status|
  within(find(".ledger__entry", text: question)) do
    label, amount = status.split(" ", 2)
    expect(page).to have_css(".ledger__status", exact_text: label)
    expect(page).to have_css(".ledger__net", text: amount) if amount
  end
end

Then("my activity should include {string} for {signed_credits} credits") do |description, amount|
  expect_activity(description, amount)
end
