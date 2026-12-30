cookbook-kafka CHANGELOG
===============

## 5.3.3

  - Miguel Negrón
    - [c81ee7d] Merge pull request #55 from redBorder/improvement/#28026_cookbook_sbom_deps
  - manegron
    - [5ef620e] Add the cookbook dependencies and the installed packages to the SBOM

## 5.3.2

  - Miguel Negrón
    - [dbe29b2] Merge pull request #54 from redBorder/improvement/#28023_actions_node24
  - manegron
    - [b0274da] Update the pinned actions to their Node 24 versions

## 5.3.1

  - Miguel Negrón
    - [4f41930] Merge pull request #50 from redBorder/improvement/#27985_pin_ci_tools
  - manegron
    - [e86eb78] Pin the CI tools and restrict the workflow token

## 5.3.0

  - Miguel Negrón
    - [f6b1c5d] Merge pull request #49 from redBorder/improvement/#27872_read_roles_with_search
  - manegron
    - [b8beddb] Take the namespaces from the caller instead of loading every role

## 5.2.1

  - Miguel Negrón
    - [65400dd] Merge pull request #48 from redBorder/feature/sbom
  - manegron
    - [65400dd] Generate the SBOM and the vulnerability report of each release

## 5.2.0

  - Miguel Negrón
    - [a44b943] Merge pull request #47 from redBorder/feature/detection_topics
  - manegron
    - [c1dbd1a] Create the topics of the detections from the start

## 5.1.0

  - Miguel Negrón
    - [2c91da5] Merge pull request #46 from redBorder/improvement/kafka_logdir_var_lib
  - manegron
    - [2c91da5] Merge pull request #46 from redBorder/improvement/kafka_logdir_var_lib
    - [388edb8] Move the kafka data out of /tmp to /var/lib/kafka

## 5.0.0

  - Miguel Negrón
    - [0243077] Merge pull request #45 from redBorder/improvement/#27292_remove_consul
  - manegron
    - [0243077] Merge pull request #45 from redBorder/improvement/#27292_remove_consul
    - [05e77af] Remove consul dependencies

## 4.0.0

  - Miguel Negrón
    - [7386fce] Merge pull request #43 from redBorder/improvement/#26884_remove_ruby_2_7_5
  - manegron
    - [7386fce] Merge pull request #43 from redBorder/improvement/#26884_remove_ruby_2_7_5
    - [db5ed57] Remove ruby-2.7.5

## 3.0.1

  - manegron
    - [d04ef11] Upload cookbook only if opscode-erchef is active

## 3.0.0

  - José Jiménez
    - [33b7a25] Add rb_trap_post

## 2.1.3

  - manegron
    - [3e39ebc] Minimal change in log message

## 2.1.2

  - manegron
    - [6b7c1c1] Rescue get rol

## 2.1.1

  - Rafael Gomez
    - [113f52e] Remove an entrie of rb_malware in kafka_topics list

## 2.1.0

  - Pablo Pérez
    - [634ea48] Add rb_malware and rb_malware_post with namespaces

## 2.0.2

  - jnavarrorb
    - [c341fab] Remove executable permissions on non-executable files

## 2.0.1

  - nilsver
    - [63e2133] remove flush cache

## 2.0.0

  - Miguel Negrón
    - [a8c53f1] Merge pull request #29 from redBorder/bugfix/#21513_minimum_number_of_topic_default_partitions_should_be_2_for_1_node
  - Rafael Gomez
    - [d5d5934] Fix num.partitions to a static value of 2 in kafka_server.properties.erb
    - [fd10c61] Fix partitions value to a static number in topics_definitions.yml.erb

## 1.3.0

  - Miguel Negrón
    - [e26d375] Merge pull request #27 from redBorder/feature/#21232_refactor_license_system_ng
  - Rafael Gomez
    - [9583295] Fix typo in kafka_topics array for flow_post_discard

## 1.2.0

  - David Vanhoucke
    - [9c83148] listen to all interfaces
  - Miguel Alvarez
    - [8bd25f6] Fix kafka server properties
    - [960958d] Fix kafka check create topics
    - [d84f3dc] Fix offset replication factor

## 1.1.1

  - Miguel Negrón
    - [e8d7ed5] Add pre and postun to clean the cookbook

## 1.1.0

  - Miguel Negrón
    - [a909f27] Merge pull request #20 from redBorder/bugfix/#13550_restrain_login_permision
    - [7cd25da] Update README.md
    - [52deeb5] Update rpm.yml
  - Luis Blanco
    - [dd1da1a] add nologin param

## 1.0.10

  - Miguel Negrón
    - Fix cookbook lint

## 1.0.9

  - Miguel Alvarez
    - [a0413f1] Added pipeline differention between proxy and manager
    - [6fa2ecd] Fixed proxy on a new kafka broker
    - [2ce66be] Fixed pipelines auto generation

## 0.0.6
 [ejimenez]
- Added redborder-kafka install
- Added sysctl after package installation

## 0.0.5
 [ejimenez] 
- Changed permissions to kafka user and group
- typo on service resource sintax
- Fixed permissions in kafka dirs
- Fixed typo on memory assignation in sysconfig kafka

## 0.0.4
 [ejimenez] - Fixed bug in brokers.list creation

## 0.0.3
 [ejimenez] 
- fixed problem in kafka-consumer and zk_hosts
- Added port to producer template  
- Added options to kafka sysconfig

## 0.0.2
- [ejimenez] - Adapted configurations

## 0.0.1
- [ejimenez] - Initial release
