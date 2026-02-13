module AD
  class ConnectionPool
    def initialize(config, size: 5, timeout: 30)
      @config = config
      @size = size
      @timeout = timeout
      @connections = []
      @mutex = Mutex.new
      @resource = ConditionVariable.new
    end

    def with_connection
      connection = acquire
      yield connection
    ensure
      release(connection)
    end

    private

    def acquire
      @mutex.synchronize do
        Timeout.timeout(@timeout) do
          while @connections.size >= @size
            @resource.wait(@mutex)
          end
          connection = Net::LDAP.new(@config)
          raise "Failed to bind to AD" unless connection.bind
          @connections << connection
          connection
        end
      end
    end

    def release(connection)
      @mutex.synchronize do
        @connections.delete(connection)
        @resource.signal
      end
    end
  end
end
