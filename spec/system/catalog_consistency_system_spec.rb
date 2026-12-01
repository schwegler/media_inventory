# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Catalog and collection consistency', type: :system do
  it 'keeps mobile sort labels readable and long collection titles available without hover' do
    user = create_and_login_user
    title = 'A very long album title with an unabridged subtitle for a shared public collection'
    album = Album.create!(title: title, artist: 'A creator')
    LibraryItem.create!(user: user, item: album, is_collected: true)
    [320, 390, 768, 1440].each do |width|
      resize_browser_viewport(width, 900)
      visit movies_path
      expect(page).to have_select('Sort by', selected: 'Recent Activity')
      navigation = find('nav[aria-label="Media catalogs"]')
      within(navigation) do
        expect(page).to have_css('a[aria-current="page"]', text: 'Movies')
        expect(page).to have_link('Video Games')
        expect(page).to have_link('Categories')
      end
      expect(navigation.evaluate_script('this.scrollWidth <= this.clientWidth')).to be true
      if width == 390
        expect(page.evaluate_script("document.querySelector('#sort').getBoundingClientRect().width")).to be > 250
      end
      expect(page.evaluate_script('document.documentElement.scrollWidth <= window.innerWidth')).to be true
      capture_ui_screenshot("catalog-#{width}")
      visit collection_path(user)
      expect(page).to have_css('.shared-collection .catalog-grid')
      expect(page).to have_link(title)
      clipping = page.evaluate_script(<<~JS)
        (() => { const el = document.querySelector('.shared-collection .card-2026-title a');
          return el.scrollHeight > el.clientHeight + 1 || el.scrollWidth > el.clientWidth + 1 })()
      JS
      expect(clipping).to be false
      capture_ui_screenshot("collection-#{width}")
      expect(page.evaluate_script('document.documentElement.scrollWidth <= window.innerWidth')).to be true
    end
  end

  it 'keeps search scoped when editing a query with the keyboard and lets the user change formats' do
    Movie.create!(title: 'Orbit film')
    Book.create!(title: 'Orbit book')
    resize_browser_viewport(320, 844)
    visit search_path(q: 'Old title', type: 'books')
    within('.search-results-form') do
      fill_in 'Search media', with: 'Orbit'
      find_field('Search media').send_keys(:enter)
    end
    expect(page).to have_link('Orbit book')
    expect(page).to have_no_link('Orbit film')
    within('.search-results-form') { click_button 'Movies' }
    expect(page).to have_link('Orbit film')
    expect(page).to have_no_link('Orbit book')
    expect(page).to have_css('button[aria-pressed="true"]', text: 'Movies')
    expect(page.evaluate_script('document.documentElement.scrollWidth <= innerWidth')).to be true
  end

  it 'makes every personal shelf reachable on a phone and keeps the game format switcher available' do
    create_and_login_user
    resize_browser_viewport(320, 844)
    visit books_path(library: 'mine')
    within('.library-shelves') { click_link 'Physical' }
    expect(page).to have_css('.library-shelves a[aria-current="page"]', text: 'Physical')
    visit video_games_path
    within('nav[aria-label="Media catalogs"]') { click_link 'Books' }
    expect(page).to have_css('h1', text: 'Books')
  end
end
