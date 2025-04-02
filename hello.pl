
print "What's your name? ";
my $name = <STDIN>;
chomp($name);

print "How old are you $name?";
my $age =<STDIN>;
chomp($age);


$name2 = "Jay Tyga";
@favColors=("Red", "Blue","Black");


print "My name is $name and I'm $age years old. $name2 is my pal, his favourite colors are $favColors[0], $favColors[1] and $favColors[2] while my favoute colors are " ;
foreach $cl(@favColors) {print "$cl "};