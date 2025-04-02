#!/usr/bin/perl
use strict;
use warnings;
use CGI;
use NetworkScanner;

# Create a new CGI object
my $cgi = CGI->new;

print $cgi->header('text/html');

# Get parameters from the form
my $subnet = $cgi->param('subnet');
my $duration = $cgi->param('duration');

# Call the scan_network function
my @devices = scan_network($subnet, $duration);

print "<html><head><title>Scan Results</title></head><body>";
print "<h1>Scan Results</h1>";
print "<ul>";
foreach my $device (@devices) {
    print "<li>$device</li>";
}
print "</ul>";
print "<a href='index.html'>Go Back</a>";
print "</body></html>";
