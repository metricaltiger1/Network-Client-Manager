package NetworkScanner;

use strict;
use warnings;

sub scan_network {
    my ($subnet, $duration) = @_;
    my @devices;

    # Simulated network scanning
    my $end_time = time() + $duration;
    while (time() < $end_time) {
        push @devices, "$subnet." . int(rand(256));  # Random device IP
        sleep(1);  # Simulate delay
    }

    return @devices;
}

1;  # success
