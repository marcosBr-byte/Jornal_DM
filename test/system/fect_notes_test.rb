require "application_system_test_case"

class FectNotesTest < ApplicationSystemTestCase
  test "the notes cycle through FECT stories and supports manual navigation" do
    user = User.create!(email: "fect-notes@example.test", password: "BrowserSecure123!", admin: true)
    stories = [ "Primeira notícia", "Segunda notícia" ].map.with_index do |title, index|
      user.articles.create!(title: title, body: "Cobertura da FECT", category: "Ciência", author: "Redação",
        environment: "fect", status: :published, published_at: (index + 1).days.ago)
    end
    File.open(Rails.root.join("app/assets/images/uma_escola_card.png")) do |image|
      stories.first.cover.attach(io: image, filename: "capa.png", content_type: "image/png")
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

    [ 320, 390, 600, 768, 1024 ].each do |width|
      page.current_window.resize_to(width, 844)
      assert page.evaluate_script("document.documentElement.scrollWidth <= window.innerWidth"), "Página excedeu a largura em #{width}px"
      assert page.evaluate_script("document.querySelector('.fect-note-cover img').offsetWidth > 0")
    end

    page.current_window.resize_to(600, 844)
    assert_no_selector "#main-navigation"
    find("button[aria-controls=main-navigation]").click
    assert_selector "#main-navigation.is-open", text: "Notícias FECT"
  end
end
