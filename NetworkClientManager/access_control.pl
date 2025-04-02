#!/usr/bin/perl
use strict;
use warnings;
use CGI;
use AccessControl;

# Create a new CGI object
my $cgi = CGI->new;

print $cgi->header('text/html');

# Get parameters from the form
my $device = $cgi->param('device');
my $method = $cgi->param('method');

if ($device && $method) {
    block_device($device, $method);
} else {
    my $unblock_device = $cgi->param('unblock_device');
    my $unblock_method = $cgi->param('unblock_method');
    if ($unblock_device && $unblock_method) {
        unblock_device($unblock_device, $unblock_method);
    }
}

print "<html><head><title>Access Control</title></head><body>";
print "<h1>Access Control Actions Completed</h1>";
print "<a href='index.html'>Go Back</a>";
print "</body></html>";
