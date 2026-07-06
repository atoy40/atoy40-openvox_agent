# @summary Used to determine the puppet-agent package location for Darwin OSes.
class openvox_agent::osfamily::darwin {
  assert_private()

  if $facts['os']['macosx']['version']['major'] =~ /^10\./ {
    $productversion_major = $facts['os']['macosx']['version']['major']
  } else {
    $productversion_array = split($facts['os']['macosx']['version']['major'], '[.]')
    $productversion_major = $productversion_array[0]
  }

  if $openvox_agent::absolute_source {
    $source = $openvox_agent::absolute_source
  } elsif ($openvox_agent::is_pe and (!$openvox_agent::use_alternate_sources)) {
    $pe_server_version = pe_build_version()
    if $openvox_agent::alternate_pe_source {
      $source = "${openvox_agent::alternate_pe_source}/packages/${pe_server_version}/${facts['platform_tag']}/${openvox_agent::package_name}-${openvox_agent::prepare::package_version}-1.osx${$productversion_major}.dmg"
    } elsif $openvox_agent::source {
      $source = "${openvox_agent::source}/packages/${pe_server_version}/${facts['platform_tag']}/${openvox_agent::package_name}-${openvox_agent::prepare::package_version}-1.osx${$productversion_major}.dmg"
    } else {
      $source = "puppet:///pe_packages/${pe_server_version}/${facts['platform_tag']}/${openvox_agent::package_name}-${openvox_agent::prepare::package_version}-1.osx${$productversion_major}.dmg"
    }
  } elsif $openvox_agent::collection =~ /core/ {
    $source = 'https://artifacts-puppetcore.puppet.com/v1/download'
  } else {
    $source = "${openvox_agent::mac_source}/mac/${openvox_agent::collection}/${productversion_major}/${openvox_agent::arch}/${openvox_agent::package_name}-${openvox_agent::prepare::package_version}-1.osx${$productversion_major}.dmg"
  }

  $destination_name = if $openvox_agent::collection =~ /core/ {
    "${openvox_agent::package_name}-${openvox_agent::prepare::package_version}-1.osx${$productversion_major}.dmg"
  } else {
    undef
  }

  class { 'openvox_agent::prepare::package':
    source           => $source,
    destination_name => $destination_name,
  }

  contain openvox_agent::prepare::package
}
