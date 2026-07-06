# @summary Determines the puppet-agent package location for Windows OSes.
class openvox_agent::osfamily::windows {
  assert_private()

  if $openvox_agent::absolute_source {
    $source = $openvox_agent::absolute_source
  } elsif $openvox_agent::source {
    $source = $openvox_agent::source
  } elsif  ($openvox_agent::is_pe and (!$openvox_agent::use_alternate_sources)) {
    $pe_server_version = pe_build_version()
    $tag = $openvox_agent::arch ? {
      'x64' => $facts['fips_enabled'] ? {
        true => 'windowsfips-x86_64',
        default => 'windows-x86_64'
      },
      'x86' => 'windows-i386'
    }
    if $openvox_agent::alternate_pe_source {
      $source = "${openvox_agent::alternate_pe_source}/packages/${pe_server_version}/${tag}/${openvox_agent::package_name}-${openvox_agent::arch}.msi"
    } else {
      $source = "puppet:///pe_packages/${pe_server_version}/${tag}/${openvox_agent::package_name}-${openvox_agent::arch}.msi"
    }
  } else {
    if $openvox_agent::collection == 'PC1' {
      $source = "${openvox_agent::windows_source}/windows/${openvox_agent::package_name}-${openvox_agent::prepare::package_version}-${openvox_agent::arch}.msi"
    } elsif $openvox_agent::collection =~ /core/ {
      $source = 'https://artifacts-puppetcore.puppet.com/v1/download'
    } else {
      $source = "${openvox_agent::windows_source}/windows/${openvox_agent::collection}/${openvox_agent::package_name}-${openvox_agent::prepare::package_version}-${openvox_agent::arch}.msi"
    }
  }

  $destination_name = if $openvox_agent::collection =~ /core/ {
    "${openvox_agent::package_name}-${openvox_agent::prepare::package_version}-${openvox_agent::arch}.msi"
  } else {
    undef
  }

  class { 'openvox_agent::prepare::package':
    source           => $source,
    destination_name => $destination_name,
  }

  contain openvox_agent::prepare::package
}
