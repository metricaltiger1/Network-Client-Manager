package UserManager;

use strict;
use warnings;
use Digest::SHA qw(sha256_hex);  


my $user_file = '../users.txt';  


sub hash_password {
    my ($password) = @_;
    return sha256_hex($password);
}


sub signup {
    my ($username, $password) = @_;

    # Check if the user already exists
    if (user_exists($username)) {
        print "Username already taken. Try another one.\n";
        return 0;
    }

    # Hash the password and store the user data
    my $hashed_password = hash_password($password);
    open(my $fh, '>>', $user_file) or die "Cannot open file: $!";
    print $fh "$username:$hashed_password\n";
    close($fh);

    print "Signup successful! You can now login.\n";
    return 1;
}

# Login function
sub login {
    my ($username, $password) = @_;

    open(my $fh, '<', $user_file) or die "Cannot open file: $!";
    while (my $line = <$fh>) {
        chomp($line);
        my ($stored_username, $stored_password) = split(':', $line);
        if ($stored_username eq $username && $stored_password eq hash_password($password)) {
            print "Login successful! Welcome $username.\n";
            return 1;
        }
    }
    close($fh);

    print "Invalid username or password.\n";
    return 0;
}

# Check if a user exists
sub user_exists {
    my ($username) = @_;

    open(my $fh, '<', $user_file) or die "Cannot open file: $!";
    while (my $line = <$fh>) {
        chomp($line);
        my ($stored_username, $stored_password) = split(':', $line);
        if ($stored_username eq $username) {
            close($fh);
            return 1;
        }
    }
    close($fh);
    return 0;
}

1;  
