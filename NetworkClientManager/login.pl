#!/usr/bin/perl
use strict;
use warnings;
use CGI;
use File::Slurp;

# Create a new CGI object
my $cgi = CGI->new;

print $cgi->header('text/html');

# Get parameters from the form
my $login_username = $cgi->param('login_username');
my $login_password = $cgi->param('login_password');

# Read users from users.txt
my $users_file = 'users.txt';
my @users = read_file($users_file);

my $authenticated = 0;

foreach my $user (@users) {
    chomp($user);
    my ($username, $password) = split(',', $user);
    if ($username eq $login_username && $password eq $login_password) {
        $authenticated = 1;
        last;
    }
}

if ($authenticated) {
    print "<html><body><h1>Login Successful</h1>";
    print "<p>Welcome, $login_username!</p>";
    print "<a href='index.html'>Go to Dashboard</a>";
} else {
    print "<html><body><h1>Login Failed</h1><p>Invalid username or password.</p>";
}

print "<a href='index.html'>Go Back</a>";
print "</body></html>";

