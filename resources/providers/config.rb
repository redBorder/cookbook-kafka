# Cookbook:: kafka
# Provider:: config

include Kafka::Datadir

action :add do
  begin
    memory = new_resource.memory
    logdir = new_resource.logdir
    datadir = new_resource.datadir.chomp('/')
    user = new_resource.user
    group = new_resource.group
    zk_hosts = new_resource.zk_hosts
    host_index = new_resource.host_index
    port = new_resource.port
    managers_list = new_resource.managers_list
    maxsize = new_resource.maxsize
    is_proxy = node['redborder']['is_proxy']
    is_manager = node['redborder']['is_manager']
    # Calculate kafka_topics that need to be created
    kafka_topics = []
    if is_manager
      kafka_topics = %w(rb_event rb_event_post
                      rb_flow rb_flow_post rb_flow_post_discard
                      rb_monitor rb_monitor_post
                      rb_loc rb_locne rb_loc_post rb_loc_post_discard rb_location
                      rb_trap rb_trap_post
                      rb_mobile
                      rb_radius
                      rb_nmsp
                      rb_mail
                      rb_metrics
                      rb_state rb_state_post
                      rb_meraki
                      rb_vault rb_vault_post
                      rb_bi rb_bi_post
                      rb_scanner rb_scanner_post
                      rb_http2k_sync
                      rb_limits
                      rb_counters
                      sflow
                      rb_wireless
                      rb_malware rb_malware_post
                      rb_ti_post
                      rb_cep rb_cep_post)
      # rb_ti_post (threat intelligence) and rb_cep, rb_cep_post (detections of redborder-cep) exist
      # from the start: vortex and the druid indexer start reading a topic that appears at its end,
      # so the first detections were lost when the first one created the topic
      # The manager passes the namespaces it already read (cookbook-rb-manager get_namespaces):
      # loading every role here took about 30 s per run with 400 roles
      namespaces = new_resource.namespaces
      if namespaces.nil?
        namespaces = []
        Chef::Role.list.each_key do |rol|
          ro = nil
          begin
            ro = Chef::Role.load rol
          rescue
            Chef::Log.error("[config] Failed to load role: #{rol}")
          end
          if ro && ro.override_attributes['redborder'] && ro.override_attributes['redborder']['namespace'] && ro.override_attributes['redborder']['namespace_uuid'] && !ro.override_attributes['redborder']['namespace_uuid'].empty?
            namespaces.push(ro.override_attributes['redborder']['namespace_uuid'])
          end
        end
      end
      namespaces = namespaces.uniq
      topics_with_namespaces = %w(rb_flow_post rb_vault_post rb_loc_post rb_event_post rb_monitor_post rb_state_post rb_bi_post rb_scanner_post rb_wireless rb_malware_post rb_trap_post rb_ti_post rb_cep_post)
      namespaces.each do |ns|
        topics_with_namespaces.each do |topic|
          kafka_topics.push("#{topic}_#{ns}")
        end
      end
    end

    if is_proxy
      kafka_topics = %w(rb_event
                      rb_flow
                      rb_monitor
                      rb_loc
                      rb_nmsp
                      rb_social
                      rb_state
                      rb_radius
                      rb_vault
                      rb_hashtag
                      sflow
                      rb_scanner
                      rb_host_discovery
                      rb_wireless)
    end

    dnf_package 'redborder-kafka' do
      action :upgrade
    end

    execute 'create_user' do
      command "/usr/sbin/useradd #{user} -s /sbin/nologin"
      ignore_failure true
      not_if "getent passwd #{user}"
    end

    directory logdir do
      owner user
      group group
      mode '0770'
      action :create
    end

    # The data of the installations before /var/lib/kafka (log.dir=/tmp/kafka) is moved to
    # datadir: meta.properties keeps the broker id, a broker started with an empty dir would
    # register with another id
    current_datadir = current_kafka_datadir
    migrate_datadir = !current_datadir.nil? && current_datadir != datadir && ::File.exist?("#{current_datadir}/meta.properties")
    if migrate_datadir
      if ::File.exist?(datadir) && !::Dir.empty?(datadir)
        Chef::Log.warn("kafka: #{datadir} is not empty, the data is kept in #{current_datadir}")
        migrate_datadir = false
      elsif same_kafka_filesystem?(current_datadir, datadir)
        # rename: instant and no extra space
        migrate_command = "rm -rf #{datadir} && mv #{current_datadir} #{datadir}"
      else
        used, free = kafka_datadir_space(current_datadir, datadir)
        if used + (1024**3) > free
          Chef::Log.warn("kafka: #{datadir} has #{free / 1024**2} MB free and #{current_datadir} uses #{used / 1024**2} MB, the data is kept in #{current_datadir}")
          migrate_datadir = false
        else
          # the copy is removed if it fails, the old dir is kept
          migrate_command = "mkdir -p #{datadir} && { cp -a #{current_datadir}/. #{datadir}/ || { find #{datadir} -mindepth 1 -delete; exit 1; }; }"
        end
      end
    end
    # without a move the broker keeps the dir that has its data
    datadir = current_datadir if !migrate_datadir && !current_datadir.nil? && current_datadir != datadir && ::File.exist?("#{current_datadir}/meta.properties")

    if migrate_datadir
      Chef::Log.info("kafka: moving the data from #{current_datadir} to #{datadir}")
      # server.properties is changed in the same command so kafka never starts with an empty dir
      execute 'migrate_kafka_datadir' do
        command "systemctl stop kafka && { #{migrate_command} || { systemctl start kafka; exit 1; }; } && chown -R #{user}:#{group} #{datadir} && (restorecon -R #{datadir} || true) && sed -i 's|^\\s*log\\.dirs\\?\\s*=.*|log.dir=#{datadir}|' /etc/kafka/server.properties"
      end
    end

    directory datadir do
      owner user
      group group
      mode '0755'
      action :create
    end

    directory '/etc/kafka' do
      owner user
      group group
      mode '0755'
    end

    template '/etc/kafka/consumer.properties' do
      source 'kafka_consumer.properties.erb'
      owner user
      group group
      cookbook 'kafka'
      mode '0644'
      retries 2
      variables(zk_hosts: zk_hosts)
    end

    template '/etc/kafka/log4j.properties' do
      source 'kafka_log4j.properties.erb'
      owner user
      group group
      mode '0644'
      cookbook 'kafka'
      retries 2
      notifies :restart, 'service[kafka]', :delayed
    end

    template '/etc/kafka/producer.properties' do
      source 'kafka_producer.properties.erb'
      owner user
      group group
      cookbook 'kafka'
      mode '0644'
      retries 2
      variables(managers_list: managers_list, port: port)
    end

    template '/etc/sysconfig/kafka' do
      source 'kafka_sysconfig.erb'
      owner user
      group group
      cookbook 'kafka'
      mode '0644'
      retries 2
      variables(memory: memory)
      notifies :restart, 'service[kafka]', :delayed
    end

    template '/etc/kafka/tools-log4j.properties' do
      source 'kafka_tools-log4j.properties.erb'
      owner user
      group group
      cookbook 'kafka'
      mode '0644'
      retries 2
    end

    template '/etc/kafka/server.properties' do
      source 'kafka_server.properties.erb'
      owner  user
      group group
      cookbook 'kafka'
      mode '0644'
      retries 2
      notifies :restart, 'service[kafka]', :delayed
      variables(is_proxy: is_proxy, managers_list: managers_list, host_index: host_index, zk_hosts: zk_hosts, maxsize: maxsize, datadir: datadir)
    end

    template '/etc/kafka/brokers.list' do
      source 'kafka_brokers.list.erb'
      owner user
      group group
      cookbook 'kafka'
      mode '0644'
      retries 2
      variables(managers_list: managers_list, port: port)
      notifies :restart, 'service[kafka]', :delayed if host_index >= 0
    end

    bootstrap_server = is_manager ? "#{node['name']}.node" : 'kafka.service'

    template '/etc/kafka/topics_definitions.yml' do
      source 'topics_definitions.yml.erb'
      owner user
      group group
      cookbook 'kafka'
      mode '0644'
      retries 2
      variables(kafka_topics: kafka_topics, managers_list: managers_list)
      notifies :run, 'bash[create_topics]', :delayed
      only_if "nc -zv #{bootstrap_server} 9092"
    end

    service 'kafka' do
      service_name 'kafka'
      supports status: true, reload: true, restart: true, start: true, enable: true
      action [:enable, :start]
    end

    #################################
    # BASH SCRIPTS
    #################################
    bash 'create_topics' do
      ignore_failure true
      code <<-EOH
          rvm ruby-3.4.11@global do /usr/lib/redborder/bin/rb_create_topics
        EOH
      user user
      group group
      action :nothing
    end

    Chef::Log.info('Kafka cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end

action :remove do
  begin
    logdir = new_resource.logdir
    datadir = new_resource.datadir

    service 'kafka' do
      supports stop: true
      action :stop
    end

    template_list = %w(/etc/kafka/brokers.list
                       /etc/kafka/server.properties
                       /etc/kafka/tools-log4j.properties
                       /etc/sysconfig/kafka
                       /etc/kafka/producer.properties
                       /etc/kafka/log4j.properties
                       /etc/kafka/consumer.properties)

    dir_list = ['/etc/kafka', datadir, '/tmp/kafka', logdir]

    # removing templates
    template_list.each do |temp|
      file temp do
        action :delete
      end
    end

    # removing directories
    dir_list.each do |dirs|
      directory dirs do
        action :delete
        recursive true
      end
    end

    dnf_package 'redborder-kafka' do
      action :remove
    end

    Chef::Log.info('Kafka cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end
