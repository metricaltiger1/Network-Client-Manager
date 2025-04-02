package AccessControl;

use strict;
use warnings;
use File::Slurp;

my $blocked_devices_file = 'blocked_devices.txt';

sub block_device {
    my ($device, $method) = @_;
    my @blocked_devices = get_blocked_devices();
    if (grep { $_ eq "$device,$method\n" } @blocked_devices) {
        print "$device is already blocked via $method.<br>";
        return;
    }

    if ($method eq 'machine') {
        my $result = system("netsh advfirewall firewall add rule name=\"Block $device\" dir=OUT action=block remoteip=$device");
        if ($result == 0) {
            log_blocked_device($device, $method);
            print "$device has been successfully blocked on the machine.<br>";
        } else {
            print "Failed to block $device on the machine. Error code: $result<br>";
        }
    }
    elsif ($method eq 'router') {
        my $result = system("curl -u admin:password -X POST http://192.168.1.1/api/block_device -d 'ip=$device'");
        if ($result == 0) {
            log_blocked_device($device, $method);
            print "$device has been successfully blocked on the router.<br>";
        } else {
            print "Failed to block $device on the router. Error code: $result<br>";
        }
    }
    elsif ($method eq 'mobile') {
        my $result = system("curl -u admin:password -X POST http://192.168.43.1/api/block_device -d 'ip=$device'");
        if ($result == 0) {
            log_blocked_device($device, $method);
            print "$device has been successfully blocked on the mobile hotspot.<br>";
        } else {
            print "Failed to block $device on the mobile hotspot. Error code: $result<br>";
        }
    }
}

sub unblock_device {
    my ($device, $method) = @_;
    my @blocked_devices = get_blocked_devices();

    my $entry = "$device,$method";
    @blocked_devices = grep { $_ ne "$entry\n" } @blocked_devices;
    write_file($blocked_devices_file, @blocked_devices);

    print "$device has been unblocked from $method.<br>";
}

sub get_blocked_devices {
    return -e $blocked_devices_file ? read_file($blocked_devices_file) : ();
}

sub log_blocked_device {
    my ($device, $method) = @_;
    append_file($blocked_devices_file, "$device,$method\n");
}

1;  # success
