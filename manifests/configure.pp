# @summary Uses $openvox_agent::config to manage settings in puppet.conf.
# It does not require management of the agent package.
class openvox_agent::configure {
  assert_private()

  $openvox_agent::config.each |$item| {
    $ensure = $item['ensure'] ? {
      undef   => present,
      default => $item['ensure'],
    }

    ini_setting { "puppet-${item['section']}-${item['setting']}":
      ensure  => $ensure,
      section => $item['section'],
      setting => $item['setting'],
      value   => $item['value'],
      path    => $openvox_agent::params::config,
    }
  }
}
