module Kafka
  module Datadir
    # log.dir (or the first of log.dirs) of the server.properties kafka runs with now
    def current_kafka_datadir(properties = '/etc/kafka/server.properties')
      return unless ::File.exist?(properties)
      datadir = ::File.read(properties)[/^\s*log\.dirs?\s*=\s*([^,\s]+)/, 1]
      datadir&.chomp('/')
    end

    # Bytes used by dir and bytes free in the file system of target (its parent while it does not exist)
    def kafka_datadir_space(dir, target)
      used = `du -sb #{dir} 2>/dev/null`.split.first.to_i
      target = ::File.dirname(target) until ::File.exist?(target)
      free = `df -B1 --output=avail #{target} 2>/dev/null`.split.last.to_i
      [used, free]
    end

    def same_kafka_filesystem?(dir, target)
      target = ::File.dirname(target) until ::File.exist?(target)
      ::File.stat(dir).dev == ::File.stat(target).dev
    end
  end
end
