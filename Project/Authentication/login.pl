use strict;
use warnings;


use lib '../Authentication';  
use UserManager;

sub show_menu {
    print "\nChoose an option:\n";
    print "1. Signup\n";
    print "2. Login\n";
    print "3. Exit\n";
    print "Your choice: ";
    my $choice = <STDIN>;
    chomp($choice);
    return $choice;
}

while (1) {
    my $choice = show_menu();
    if ($choice == 1) {
        print "Enter username: ";
        my $username = <STDIN>;
        chomp($username);

        print "Enter password: ";
        my $password = <STDIN>;
        chomp($password);

        UserManager::signup($username, $password);
    }
    elsif ($choice == 2) {
        print "Enter username: ";
        my $username = <STDIN>;
        chomp($username);

        print "Enter password: ";
        my $password = <STDIN>;
        chomp($password);

        if (UserManager::login($username, $password)) {
            last;  
        }
    }
    elsif ($choice == 3) {
        print "Exiting...\n";
        exit;
    } else {
        print "Invalid option. Try again.\n";
    }
}

1;  # success
