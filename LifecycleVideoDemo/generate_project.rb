#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "pathname"
require "xcodeproj"

ROOT = Pathname.new(__dir__).expand_path
PROJECT_NAME = "LifecycleVideoDemo"
APP_DIR = ROOT.join(PROJECT_NAME)
PROJECT_PATH = ROOT.join("#{PROJECT_NAME}.xcodeproj")

def relpath(path)
  Pathname.new(path).expand_path.relative_path_from(ROOT).to_s
end

FileUtils.rm_rf(PROJECT_PATH) if PROJECT_PATH.exist?

project = Xcodeproj::Project.new(PROJECT_PATH.to_s)

project.build_configurations.each do |config|
  config.build_settings["SWIFT_VERSION"] = "5.0"
  config.build_settings["IPHONEOS_DEPLOYMENT_TARGET"] = "16.0"
end

target = project.new_target(:application, PROJECT_NAME, :ios, "16.0")

target.build_configurations.each do |config|
  config.build_settings["PRODUCT_BUNDLE_IDENTIFIER"] = "com.demo.LifecycleVideoDemo"
  config.build_settings["INFOPLIST_FILE"] = relpath(APP_DIR.join("Resources/Info.plist"))
  config.build_settings["ASSETCATALOG_COMPILER_APPICON_NAME"] = "AppIcon"
  config.build_settings["MARKETING_VERSION"] = "1.0"
  config.build_settings["CURRENT_PROJECT_VERSION"] = "1"
  config.build_settings["TARGETED_DEVICE_FAMILY"] = "1,2"
  config.build_settings["SWIFT_VERSION"] = "5.0"
  config.build_settings["IPHONEOS_DEPLOYMENT_TARGET"] = "16.0"
end

frameworks_group = project.frameworks_group

def add_sdk_framework(target, frameworks_group, framework_name)
  ref = frameworks_group.new_file("System/Library/Frameworks/#{framework_name}.framework")
  ref.source_tree = "SDKROOT"
  target.frameworks_build_phase.add_file_reference(ref)
end

add_sdk_framework(target, frameworks_group, "UIKit")
add_sdk_framework(target, frameworks_group, "AVFoundation")
add_sdk_framework(target, frameworks_group, "AVKit")
add_sdk_framework(target, frameworks_group, "Foundation")

app_group       = project.main_group.new_group(PROJECT_NAME)
sources_group   = app_group.new_group("Sources")
resources_group = app_group.new_group("Resources")

app_src_group  = sources_group.new_group("App")
ui_group       = sources_group.new_group("UI")
models_group   = sources_group.new_group("Models")
stores_group   = sources_group.new_group("Stores")

services_group  = sources_group.new_group("Services")
screens_group   = sources_group.new_group("Features")
discover_group  = screens_group.new_group("Discover")
favorites_group = screens_group.new_group("Favorites")
countries_group = screens_group.new_group("Countries")
lifecycle_group = screens_group.new_group("Lifecycle")

def group_for_file(relpath, groups)
  case relpath
  when %r{Sources/App/}                  then groups.fetch(:app)
  when %r{Sources/UI/}                   then groups.fetch(:ui)
  when %r{Sources/Models/}               then groups.fetch(:models)
  when %r{Sources/Stores/}               then groups.fetch(:stores)
  when %r{Sources/Services/}             then groups.fetch(:services)
  when %r{Sources/Features/Discover/}    then groups.fetch(:discover)
  when %r{Sources/Features/Favorites/}   then groups.fetch(:favorites)
  when %r{Sources/Features/Countries/}   then groups.fetch(:countries)
  when %r{Sources/Features/Lifecycle/}   then groups.fetch(:lifecycle)
  else groups.fetch(:fallback)
  end
end

Dir.glob(APP_DIR.join("Sources/**/*.swift")).sort.each do |file|
  rel   = relpath(file)
  group = group_for_file(rel, {
    app:       app_src_group,
    ui:        ui_group,
    models:    models_group,
    stores:    stores_group,
    services:  services_group,
    discover:  discover_group,
    favorites: favorites_group,
    countries: countries_group,
    lifecycle: lifecycle_group,
    fallback:  sources_group,
  })
  ref = group.new_file(rel)
  target.add_file_references([ref])
end

info_plist_ref = resources_group.new_file(relpath(APP_DIR.join("Resources/Info.plist")))
info_plist_ref.include_in_index = "0"

assets_ref = resources_group.new_file(relpath(APP_DIR.join("Resources/Assets.xcassets")))
target.resources_build_phase.add_file_reference(assets_ref)

project.save
puts "Generated: #{PROJECT_PATH}"
