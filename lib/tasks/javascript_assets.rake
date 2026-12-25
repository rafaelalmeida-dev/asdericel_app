namespace :assets do
  desc "Bundle the browser JavaScript with esbuild"
  task build_javascript: "css:build" do
    system("yarn", "run", "build:js", exception: true)
  end
end

Rake::Task["assets:precompile"].enhance(["assets:build_javascript"])
