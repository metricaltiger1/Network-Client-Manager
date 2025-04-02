#!/usr/bin/perl
use strict;
use warnings;
use CGI;
use File::Slurp;

print "Content-type: text/html\n\n";
print "<html><head><title>Blocked Devices</title></head><body>";
print "<h1>Blocked Devices</h1>";

my $blocked_devices_file = '../blocked_devices.txt';
my @blocked_devices = read_file($blocked_devices_file);

if (@blocked_devices) {
    print "<ul>";
    foreach my $device (@blocked_devices) {
        chomp($device);
        print "<li>$device</li>";
    }
    print "</ul>";
} else {
    print "<p>No devices are currently blocked.</p>";
}

print "<a href='index.html'>Go Back</a>";
print "</body></html>";
