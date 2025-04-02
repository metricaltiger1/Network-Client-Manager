#!/usr/bin/perl
use strict;
use warnings;
use CGI;
use File::Slurp;

# Create a new CGI object
my $cgi = CGI->new;

print $cgi->header('text/html');

# Get parameters from the form
my $username = $cgi->param('username');
my $password = $cgi->param('password');

# Append new user to users.txt
my $users_file = 'users.txt';

# Check if the username already exists
if (grep { $_ eq "$username\n" } read_file($users_file)) {
    print "<html><body><h1>Signup Failed</h1><p>Username already exists.</p>";
} else {
    append_file($users_file, "$username,$password\n");
    print "<html><body><h1>Signup Successful</h1><p>You can now login.</p>";
}

print "<a href='index.html'>Go Back</a>";
print "</body></html>";
