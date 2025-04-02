package LogManager;

use strict;
use warnings;

sub log_event {
    my ($message) = @_;
    open(my $fh, '>>', '../network_log.txt') or die "Cannot open log file: $!";
    print $fh "$message\n";
    close($fh);
}

1;
