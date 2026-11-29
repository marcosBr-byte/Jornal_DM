require "application_system_test_case"

class FectNotesTest < ApplicationSystemTestCase
  test "the notes cycle through FECT stories and supports manual navigation" do
    user = User.create!(email: "fect-notes@example.test", password: "BrowserSecure123!", admin: true)
    [ "Primeira notícia", "Segunda notícia" ].each_with_index do |title, index|
      user.articles.create!(title: title, body: "Cobertura da FECT", category: "Ciência", author: "Redação",
        environment: "fect", status: :published, published_at: (index + 1).days.ago)
    end

    visit fect_path

    within("#fect-recent .fect-notes") do
      assert_selector ".is-current h3", text: "Primeira notícia"
      first_color = find(".is-current .fect-note").style("background-image").fetch("background-image")
      find(".fect-note-window").hover
      assert_selector ".is-current h3", text: "Segunda notícia", wait: 8
      second_color = find(".is-current .fect-note").style("background-image").fetch("background-image")
      refute_equal first_color, second_color
      assert_selector ".is-current h3", text: "Primeira notícia", wait: 8
      assert_no_selector 'button[aria-label="Pausar"]'
      find('button[aria-label="Próxima"]').click
      assert_selector ".is-current h3", text: "Segunda notícia"
      find('button[aria-label="Anterior"]').click
      assert_selector ".is-current h3", text: "Primeira notícia"
    end

    page.current_window.resize_to(390, 844)
    assert page.evaluate_script("document.documentElement.scrollWidth <= window.innerWidth")
  end
end
