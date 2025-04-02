use strict;
use warnings;


use lib '../Authentication'; 
use lib '../Modules';         


use UserManager;
use NetworkScanner;
use LogManager;
use AccessControl;

# User authentication (login)
require '../Authentication/login.pl'; 

# Main menu display
sub show_main_menu {
    print "\n--- Network Client Manager ---\n";
    print "1. Show connected devices\n";
    print "2. Show blocked devices\n";
    print "3. Scan network\n";
    print "4. Block a specific device\n";
    print "5. Unblock a device\n";
    print "6. Exit\n";
    print "Choose an option: ";
}

# Function to get a valid choice from the user
sub get_valid_choice {
    my ($min, $max) = @_;
    my $choice;
    while (1) {
        $choice = <STDIN>;
        chomp($choice);
        if ($choice =~ /^\d+$/ && $choice >= $min && $choice <= $max) {
            return $choice;
        } else {
            print "Invalid selection. Please choose a number between $min and $max: ";
        }
    }
}

# Main functionality after login
while (1) {
    show_main_menu();
    my $choice = get_valid_choice(1, 6);

    if ($choice == 1) {
        # Show connected devices
        my $subnet = "192.168.1";  
        my @devices = NetworkScanner::scan_network($subnet, 10);  # Scan for 10 seconds

        print "Connected devices:\n";
        foreach my $device (@devices) {
            print "$device\n";
        }
    }
    elsif ($choice == 2) {
        # Show blocked devices
        my @blocked_devices = AccessControl::get_blocked_devices();
        print "Blocked devices:\n";
        if (@blocked_devices) {
            foreach my $device (@blocked_devices) {
                print "$device";
            }
        } else {
            print "No blocked devices.\n";
        }
    }
    elsif ($choice == 3) {
        # Scan the network
        my $subnet = "192.168.1"; 
        print "\nScanning network for 10 seconds...\n";
        my @devices = NetworkScanner::scan_network($subnet, 10);  # Scan for 10 seconds

        print "Devices found on the network:\n";
        foreach my $device (@devices) {
            print "$device\n";
            LogManager::log_event("Device detected: $device");

            print "Block this device? (y/n): ";
            my $block_choice = <STDIN>;
            chomp($block_choice);
            if ($block_choice eq 'y') {
                AccessControl::block_device($device);
                LogManager::log_event("Device blocked: $device");
            }
        }
    }
    elsif ($choice == 4) {
        # Block a specific device
        while (1) {
            print "Enter the IP address to block: ";
            my $ip_to_block = <STDIN>;
            chomp($ip_to_block);
            
            print "Choose the blocking method:\n";
            print "1. Block on machine only\n";
            print "2. Block on router only\n";
            print "3. Block on hotspot only\n";  
            print "Choose an option: ";
            my $method_choice = get_valid_choice(1, 3);

            my $method;
            if ($method_choice == 1) {
                $method = 'machine';
            } elsif ($method_choice == 2) {
                $method = 'router';
            } elsif ($method_choice == 3) {
                $method = 'mobile';  
            }

            AccessControl::block_device($ip_to_block, $method);
            
            print "Do you want to block another device? (y/n): ";
            my $continue = <STDIN>;
            chomp($continue);
            last if $continue ne 'y';
        }
    }
    elsif ($choice == 5) {
        # Unblock a device
        while (1) {
            my @blocked_devices = AccessControl::get_blocked_devices();
            if (@blocked_devices) {
                print "Blocked devices:\n";
                for my $index (0 .. $#blocked_devices) {
                    print "$index. $blocked_devices[$index]";
                }
                print "Enter the number of the device to unblock: ";
                
                my $index_to_unblock = get_valid_choice(0, $#blocked_devices);  

                print "Choose where to unblock from:\n";  
                print "1. Unblock from machine\n";
                print "2. Unblock from router\n";
                print "3. Unblock from hotspot\n";
                print "Choose an option: ";
                my $unblock_choice = get_valid_choice(1, 3); 

                my $unblock_method;
                if ($unblock_choice == 1) {
                    $unblock_method = 'machine';
                } elsif ($unblock_choice == 2) {
                    $unblock_method = 'router';
                } elsif ($unblock_choice == 3) {
                    $unblock_method = 'mobile'; 
                }

                my $device_to_unblock = (split(',', $blocked_devices[$index_to_unblock]))[0];  
                AccessControl::unblock_device($device_to_unblock, $unblock_method);
            } else {
                print "No devices to unblock.\n";
            }
            
            print "Do you want to unblock another device? (y/n): ";
            my $continue = <STDIN>;
            chomp($continue);
            last if $continue ne 'y';
        }
    }
    elsif ($choice == 6) {
        print "Exiting...\n";
        exit;
    }
    else {
        print "Invalid option. Please try again.\n";
    }
}
