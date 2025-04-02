package NetworkScanner;

use strict;
use warnings;

sub scan_network {
    my ($subnet, $duration) = @_;
    my @devices;



    my $end_time = time() + $duration;
    while (time() < $end_time) {
        # Simulate finding a device
        push @devices, "$subnet." . int(rand(256));  
        sleep(1);  
    }

    return @devices;
}

1;  
