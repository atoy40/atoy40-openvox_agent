Facter.add(:openvox_agent_pid) do
  setcode { Process.pid }
end
