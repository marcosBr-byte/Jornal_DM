require "application_system_test_case"
class MotionBrowserTest < ApplicationSystemTestCase
  setup do
    @user = User.create!(email: "motion-browser@example.test", password: "MotionBrowserPassword123!", admin: true)
    @user.articles.create!(title: "Notícias em movimento", body: "Uma escola conectada", category: "Tecnologia", author: "Equipe", status: :published)
  end

  test "headlines animate even with a previously saved pause" do
    visit root_path
    page.execute_script("localStorage.setItem('jornaldm_motion', 'paused')")
    [ [ 390, 844 ], [ 1440, 1000 ] ].each do |width, height|
      page.current_window.resize_to(width, height)
      visit root_path
      assert_no_selector ".motion-button"
      assert_equal "news-ticker", page.evaluate_script("getComputedStyle(document.querySelector('.ticker-track')).animationName")
      assert page.evaluate_script("document.documentElement.scrollWidth <= window.innerWidth")
    end
  ensure
    page.execute_script("localStorage.removeItem('jornaldm_motion')")
  end
end
