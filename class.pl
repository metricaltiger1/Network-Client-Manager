#!/usr/bin/perl
use strict;
use warnings;


print "Hello! Welcome to my Perl learning progress program.\n";

# Ask for the user's name, get user's input
print "Please enter your name: ";
my $name = <STDIN>;
chomp($name);  # Remove the newline character

print "Hi, $name! Let's get to know more about you.\n";

# Ask for favourite numbers (demonstrating arrays and loops)
my @favourite_numbers;
for my $i (1..3) {
    print "Please enter your favourite number $i: ";
    my $num = <STDIN>;
    chomp($num);
    push(@favourite_numbers, $num);  # Add the number to the array
}


print "\nYour favourite numbers are: " . join(", ", @favourite_numbers) . "\n";


my $sum = 0;
foreach my $num (@favourite_numbers) {
    $sum += $num;
}
print "The sum of your favourite numbers is: $sum\n";


my $logfile = "user_log.txt";


open(my $log_fh, '>>', $logfile) or die "Could not open log file: $!\n";

# Write the user interaction to the log
print $log_fh "User: $name\n";
print $log_fh "Favourite Numbers: " . join(", ", @favourite_numbers) . "\n";
print $log_fh "Sum of numbers: $sum\n";
print $log_fh "Hi $name, you interactively logged on: " . localtime() . "\n";
print $log_fh "-------------------------\n";

close($log_fh);  # Close the file handle


print "\nYour details have been saved to 'user_log.txt'. Thank you, $name!\n";
