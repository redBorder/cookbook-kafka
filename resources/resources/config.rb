# Cookbook:: kafka
# Resource:: config

actions :add, :remove
default_action :add

attribute :memory, kind_of: Integer, default: 524288
attribute :logdir, kind_of: String, default: '/var/log/kafka'
# /tmp is cleaned by systemd-tmpfiles (files untouched for 10 days): the data of the
# installations that used /tmp/kafka is moved here by the :add action
attribute :datadir, kind_of: String, default: '/var/lib/kafka'
attribute :user, kind_of: String, default: 'kafka'
attribute :group, kind_of: String, default: 'kafka'
attribute :host_index, kind_of: Integer, default: 0
attribute :zk_hosts, kind_of: String, default: 'localhost:2181'
attribute :managers_list, kind_of: Array, default: ['localhost']
attribute :port, kind_of: Integer, default: 9092
attribute :maxsize, kind_of: Float, default: 1024.0
attribute :ipaddress, kind_of: String, default: '127.0.0.1'
# UUIDs of the namespaces (topics <topic>_<uuid>). nil: read from the roles
attribute :namespaces, kind_of: Array, default: nil
