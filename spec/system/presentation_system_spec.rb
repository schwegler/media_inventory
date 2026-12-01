# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Presentation and keyboard access', type: :system do
  before { resize_browser_viewport(1440, 1000) }

  it 'keeps item navigation compact when scrolling and restores account menu focus' do
    create_and_login_user
    movie = Movie.create!(title: 'Compact header')
    visit movie_path(movie)
    expect(page).to have_css('[data-controller~="mobile-menu"][data-connected="true"]')
    expect(page).to have_css('[data-controller="floating-header"][data-connected="true"]')
    expect(page).not_to have_css('.combined-header')
    expect(page).to have_css('.workspace-primary-nav', visible: true)
    find('.browse-navigation > summary').send_keys(:enter)
    expect(page).to have_link('Movies', visible: true)
    find('.browse-navigation > summary').send_keys(:escape)
    expect(page).to have_no_css('.browse-navigation[open]')
    expect(page).to have_css('.browse-navigation > summary:focus')
    page.execute_script('window.scrollTo(0, 400)')
    expect(page).to have_css('.combined-header')
    pinned_bottom = page.evaluate_script('document.querySelector(".app-header").getBoundingClientRect().bottom')
    expect(pinned_bottom).to be <= 90
    click_button 'Account menu'
    expect(page).to have_link('Settings', visible: true)
    page.driver.browser.action.send_keys(:escape).perform
    focused_label = page.evaluate_script('document.activeElement.getAttribute("aria-label")')
    expect(focused_label).to eq('Account menu')
    expect(page).to have_css('[aria-label="Account menu"][aria-expanded="false"]')
    page.execute_script('window.scrollTo(0, 0)')
    expect(page).not_to have_css('.combined-header')
    expect(page).to have_css('.workspace-primary-nav', visible: true)
    page.execute_script('window.scrollTo(0, 400)')
    resize_browser_viewport(320, 844)
    click_button 'Search Trove and supported catalogs'
    expect(page.evaluate_script('document.activeElement.classList.contains("global-search-input")')).to be true
    page.driver.browser.action.send_keys(:escape).perform
    expect(page.evaluate_script('document.activeElement.getAttribute("aria-label")'))
      .to eq('Search Trove and supported catalogs')
  end

  it 'supports narrow navigation, restores menu focus, and previews and persists profile themes' do
    user = create_and_login_user
    resize_browser_viewport(390, 844)
    visit movies_path
    expect(page).to have_css('[data-controller~="mobile-menu"][data-connected="true"]')
    click_button 'Toggle navigation'
    expect(page).to have_link('Settings', visible: true)
    page.find('.mobile-menu-btn').send_keys(:escape)
    expect(page).to have_css('[data-mobile-menu-target="button"][aria-expanded="false"]')
    expect(page.evaluate_script('document.activeElement.getAttribute("data-mobile-menu-target")')).to eq('button')
    visit settings_appearance_path
    expect(page).to have_css('[data-controller="appearance"][data-connected="true"]')
    within('fieldset.appearance-choices', text: 'Profile accent') { choose 'Garden moss' }
    choose 'Solid'
    expect(page).to have_css('.profile-preview[data-profile-accent="moss"][data-profile-header="solid"]')
    choose 'Dark'
    click_button 'Save preferences'
    expect(page).to have_content('Appearance preferences saved.')
    expect(page).to have_css('html[data-theme="dark"]')
    expect(user.reload.theme).to eq('dark')
    expect(user.profile_accent).to eq('moss')
  end

  it 'supports keyboard menus, a modal focus trap and focus restoration' do
    create_and_login_user
    visit movies_path
    settled = 'html:not([aria-busy="true"]):not([data-turbo-preview]):not(:active-view-transition)'
    expect(page).to have_css("#{settled} .catalog-page", visible: :all)
    expect(page).to have_css('[data-controller="dropdown"][data-connected="true"]')
    click_button 'Add to library'
    expect(page.evaluate_script('document.activeElement.textContent')).to include('Log Movie')
    page.driver.browser.action.send_keys(:arrow_down).perform
    expect(page.evaluate_script('document.activeElement.textContent')).to include('Log Album')
    page.driver.browser.action.send_keys(:escape).perform
    expect(page.evaluate_script('document.activeElement.getAttribute("aria-label")')).to eq('Add to library')
    click_button 'Add to library'
    click_link 'Log Movie'
    expect(page).to have_css('[role="dialog"][aria-modal="true"]')
    expect(page).to have_css('[data-controller="modal"][data-connected="true"]')
    expect(page.evaluate_script('document.activeElement.closest("[role=dialog]") !== null')).to be true
    click_button 'Close modal'
    expect(page).not_to have_css('[role="dialog"]')
    expect(page.evaluate_script('document.activeElement.textContent')).to include('Log Movie')
  end

  it 'supports profile navigation, keyboard auth tabs and failed artwork without retry loops' do
    user = create_and_login_user
    movie = Movie.create!(title: 'Broken artwork', thumbnail_url: 'https://images.example.test/dead.jpg')
    LibraryItem.create!(user: user, item: movie, is_collected: true)
    visit movie_path(movie)
    # Stored covers return a valid placeholder; simulate a browser image failure explicitly.
    page.execute_script(<<~JS)
      const image = document.querySelector(".media-cover img")
      image.removeAttribute("srcset")
      image.src = "/missing-artwork.svg"
    JS
    expect(page).to have_css('img[data-failed="true"]', visible: :hidden)
    expect(page).to have_content('Artwork unavailable')
    visit user_path(user)
    within('.library-profile-tabs') { click_link 'Collection' }
    expect(page).to have_css('.library-profile-tabs a[aria-current="page"]', text: 'Collection')
    expect(page).to have_content('Broken artwork')
    visit login_path
    expect(page).to have_css('[data-controller="tabs"][data-connected="true"]')
    page.find('[role="tab"][data-tab-name="email"]').send_keys(:arrow_right)
    expect(page).to have_css('[role="tab"][data-tab-name="bsky-oauth"][aria-selected="true"]')
  end

  it 'shows refresh results and moves keyboard focus to the opened metadata disclosure' do
    create_and_login_user
    show = TvShow.create!(title: 'Refreshable show')
    show.update_columns(api_id: '42')
    stub_request(:get, 'https://api.tvmaze.com/shows/42').to_return(body: { network: { name: 'A network' } }.to_json)
    stub_request(:get, 'https://api.tvmaze.com/shows/42/episodes?specials=1').to_return(body: [].to_json)
    visit tv_show_path(show)
    find('#metadata-health summary').click
    click_button 'Refresh metadata'
    expect(page).to have_css('#metadata-health[open][data-refresh-result="true"]')
    expect(page).to have_content('Metadata refreshed. Your library history and reviews are preserved.')
    expect(page.evaluate_script('document.activeElement.closest("#metadata-health") !== null')).to be true
    expect(show.reload.network).to eq('A network')
  end

  it 'does not shift overview layout when expanding the share disclosure' do
    movie = Movie.create!(title: 'Stable Header Movie', director: 'Director Name', release_year: 2024)
    visit movie_path(movie)
    expect(page).to have_css('.media-overview')

    title_before = page.evaluate_script('document.querySelector(".media-identity h1").getBoundingClientRect().top')
    cover_before = page.evaluate_script('document.querySelector(".media-cover").getBoundingClientRect().top')
    stats_before = page.evaluate_script('document.querySelector(".media-overview-stats").getBoundingClientRect().top')
    share_before = page.evaluate_script('document.querySelector(".media-share summary").getBoundingClientRect().top')

    find('.media-share summary').click
    expect(page).to have_css('.media-share[open]')

    title_after = page.evaluate_script('document.querySelector(".media-identity h1").getBoundingClientRect().top')
    cover_after = page.evaluate_script('document.querySelector(".media-cover").getBoundingClientRect().top')
    stats_after = page.evaluate_script('document.querySelector(".media-overview-stats").getBoundingClientRect().top')
    share_after = page.evaluate_script('document.querySelector(".media-share summary").getBoundingClientRect().top')

    expect(title_after).to eq(title_before)
    expect(cover_after).to eq(cover_before)
    expect(stats_after).to eq(stats_before)
    expect(share_after).to eq(share_before)
  end

  it 'focuses the form error summary and associates it with the rejected field' do
    visit signup_path
    within('form.standard-form') do
      fill_in 'Name', with: 'New reader'
      fill_in 'Email', with: 'new-reader@example.test'
      fill_in 'Password', with: 'password123', exact: true
      fill_in 'Confirmation', with: 'different-password'
      click_button 'Sign up'
    end
    summary = find('.form-errors:focus[role="alert"]')
    expect(summary).to have_text(/confirmation/i)
    expect(page).to have_css("form input[aria-invalid='true'][aria-describedby~='#{summary[:id]}']")
  end
end
