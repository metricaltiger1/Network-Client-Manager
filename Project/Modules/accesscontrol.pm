package AccessControl;

use strict;
use warnings;
use File::Slurp;

my $blocked_devices_file = '../blocked_devices.txt';

# Function to block a device
sub block_device {
    my ($device, $method) = @_;

    # Check if the device is already blocked
    my @blocked_devices = get_blocked_devices();
    if (grep { $_ eq "$device,$method\n" } @blocked_devices) {
        print "$device is already blocked via $method.\n";
        return;
    }

    # Block the device on the specified method
    if ($method eq 'machine') {
        my $result = system("netsh advfirewall firewall add rule name=\"Block $device\" dir=OUT action=block remoteip=$device");
        if ($result == 0) {
            log_blocked_device($device, $method);
            print "$device has been successfully blocked on the machine.\n";
        } else {
            print "Failed to block $device on the machine. Error code: $result\n";
        }
    }
    elsif ($method eq 'router') {
        # Router blocking logic
        my $result = system("curl -u admin:password -X POST http://192.168.1.1/api/block_device -d 'ip=$device'");
        if ($result == 0) {
            log_blocked_device($device, $method);
            print "$device has been successfully blocked on the router.\n";
        } else {
            print "Failed to block $device on the router. Error code: $result\n";
        }
    }
    elsif ($method eq 'mobile') {
        # Mobile hotspot blocking logic
        my $result = system("curl -u admin:password -X POST http://192.168.43.1/api/block_device -d 'ip=$device'");
        if ($result == 0) {
            log_blocked_device($device, $method);
            print "$device has been successfully blocked on the mobile hotspot.\n";
        } else {
            print "Failed to block $device on the mobile hotspot. Error code: $result\n";
        }
    }
}


# Function to unblock a device
sub unblock_device {
    my ($device, $method) = @_;

    my @blocked_devices = get_blocked_devices();
    my $found = 0;

    # Iterate to find the device and method
    for my $entry (@blocked_devices) {
        chomp($entry);  
        my ($blocked_device, $blocked_method) = split(',', $entry);
        if ($blocked_device eq $device && $blocked_method eq $method) {
            $found = 1;
            last;
        }
    }

    unless ($found) {
        print "$device is not currently blocked via $method.\n";
        return;
    }

    # Unblocking logic
    if ($method eq 'machine') {
        my $result = system("netsh advfirewall firewall delete rule name=\"Block $device\"");
        if ($result == 0) {
            update_blocked_device($device, $method, 0);
            print "$device has been successfully unblocked from the machine.\n";
        } else {
            print "Failed to unblock $device from the machine. Error code: $result\n";
        }
    }
    elsif ($method eq 'router') {
        # Router unblocking logic
        my $result = system("curl -u admin:password -X DELETE http://192.168.1.1/api/unblock_device -d 'ip=$device'");
        if ($result == 0) {
            update_blocked_device($device, $method, 0);
            print "$device has been successfully unblocked from the router.\n";
        } else {
            print "Failed to unblock $device from the router. Error code: $result\n";
        }
    }
    elsif ($method eq 'mobile') {
        # Mobile hotspot unblocking logic
        my $result = system("curl -u admin:password -X DELETE http://192.168.43.1/api/unblock_device -d 'ip=$device'");
        if ($result == 0) {
            update_blocked_device($device, $method, 0);
            print "$device has been successfully unblocked from the mobile hotspot.\n";
        } else {
            print "Failed to unblock $device from the mobile hotspot. Error code: $result\n";
        }
    }
}


# Function to log blocked devices to a file
sub log_blocked_device {
    my ($device, $method) = @_;
    open my $fh, '>>', $blocked_devices_file or die "Could not open '$blocked_devices_file': $!";
    print $fh "$device,$method\n";  
    close $fh;
}

# Function to update the blocked device entry
sub update_blocked_device {
    my ($device, $method, $block_status) = @_;
    my @blocked_devices = read_file($blocked_devices_file);
    
   
    @blocked_devices = grep { !($_ eq "$device,$method\n") } @blocked_devices;

    # If still blocked elsewhere, keep the entry
    if ($block_status) {
        log_blocked_device($device, $method);
    } else {
        # Check if still blocked by other methods
        if (grep { (split(',', $_))[0] eq $device } @blocked_devices) {
            # Do not remove the entry if blocked by another method
            return;
        }
    }

    write_file($blocked_devices_file, @blocked_devices);  
}

# Function to get blocked devices
sub get_blocked_devices {
    my @devices = read_file($blocked_devices_file);
    return @devices;  
}

1; 
