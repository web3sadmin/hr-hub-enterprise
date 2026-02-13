every 15.minutes do
  runner "AdSyncJob.perform_later"
end
