#!/usr/bin/perl
use strict;
use warnings;
use lib '.';  # Include current directory in @INC
use CGI;
use File::Slurp;
use Digest::SHA qw(sha256_hex);  # Used for password hashing
use NetworkScanner;  # Assuming your scanning logic is in this module

my $cgi = CGI->new;
print $cgi->header('text/html');

my $action = $cgi->param('action');

if ($action eq 'signup') {
    my $username = $cgi->param('username');
    my $password = $cgi->param('password');
    signup($username, $password);
} elsif ($action eq 'login') {
    my $username = $cgi->param('username');
    my $password = $cgi->param('password');
    login($username, $password);
} elsif ($action eq 'block_device') {
    my $device_ip = $cgi->param('device_ip');
    block_device($device_ip);
} elsif ($action eq 'view_blocked_devices') {
    view_blocked_devices();
} elsif ($action eq 'scan_network') {
    my $subnet = $cgi->param('subnet');
    my $duration = $cgi->param('duration');
    scan_network($subnet, $duration);
}

sub signup {
    my ($username, $password) = @_;
    my $user_file = 'users.txt';
    my @existing_users = read_file($user_file);
    my $pbkdf2 = Crypt::PBKDF2->new(
        cost => 8,
        salt_len => 16,
        hash_len => 32,
        iterator => 1000,
    );

    # Check for existing users
    foreach my $line (@existing_users) {
        my ($existing_username) = split(',', $line);
        if ($existing_username eq $username) {
            print $cgi->p("Username already exists. Please choose another one.");
            return;
        }
    }

    # Create a new user
    my $salt = $pbkdf2->generate_salt;
    my $hashed_password = $pbkdf2->generate($password, $salt);
    
    # Save new user details to the file
    open my $fh, '>>', $user_file or die "Could not open '$user_file': $!";
    print $fh "$username,$salt,$hashed_password\n";
    close $fh;

    # Inform the user of success and provide a link to log in
    print $cgi->p("Signup successful! You can now log in.");
    print $cgi->p($cgi->a({href => "login.html"}, "Login here."));
}


sub login {
    my ($username, $password) = @_;
    my $user_file = 'users.txt';
    my @existing_users = read_file($user_file);

    # Hash the input password
    my $hashed_input_password = sha256_hex($password);

    foreach my $line (@existing_users) {
        my ($existing_username, $existing_hashed_password) = split(',', $line);
        if ($existing_username eq $username) {
            if ($hashed_input_password eq $existing_hashed_password) {
                print $cgi->p("Login successful! Redirecting to dashboard...");
                print $cgi->p($cgi->a({href => "dashboard.html"}, "Go to Dashboard"));
                return;
            } else {
                print $cgi->p("Invalid username or password.");
                print $cgi->p($cgi->a({href => "login.html"}, "Try again."));
                return;
            }
        }
    }

    print $cgi->p("Invalid username or password.");
    print $cgi->p($cgi->a({href => "login.html"}, "Try again."));
}

sub block_device {
    my ($device_ip) = @_;
    my $blocked_file = 'blocked_devices.txt';
    open my $fh, '>>', $blocked_file or die "Could not open '$blocked_file': $!";
    print $fh "$device_ip\n";
    close $fh;

    print $cgi->p("Device $device_ip has been blocked.");
}

sub view_blocked_devices {
    my $blocked_file = 'blocked_devices.txt';
    my @blocked_devices = read_file($blocked_file);
    
    print $cgi->ul(
        map { $cgi->li($_) } @blocked_devices
    );
}

sub scan_network {
    my ($subnet, $duration) = @_;
    my @devices = NetworkScanner::scan_network($subnet, $duration);
    
    print $cgi->p("Scanned devices:");
    print $cgi->ul(
        map { $cgi->li($_) } @devices
    );
}

1;  # Return true to indicate successful loading of the module
