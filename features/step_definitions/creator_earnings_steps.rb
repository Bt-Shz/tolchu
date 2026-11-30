Then("my creator earnings total should be {credits} credits") do |amount|
  expect(page).to have_css("#creator-earnings-total", exact_text: helpers.credits(amount))
end
