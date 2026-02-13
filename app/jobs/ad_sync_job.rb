class AdSyncJob < ApplicationJob
  queue_as :default
  
  def perform
    ad = ADService.new
    if ad.healthy?
      ad.full_sync
    end
  end
end
