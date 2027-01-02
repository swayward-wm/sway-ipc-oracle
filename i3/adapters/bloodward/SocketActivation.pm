package SocketActivation;
# sway's launcher with the two differences that bloodward needs. Everything else,
# translations included, is sway's own file (linked as swaycal/SwayActivation.pm), so
# the two cannot drift apart. Each edit must match exactly once, or nothing runs.
#
#   * bloodward announces its X server in its own words.
#   * It has no -d. Its log always says what this adapter reads.

use strict;
use warnings;

my $source = "$ENV{STAGE}/swaycal/SwayActivation.pm";
open(my $in, '<', $source) or die "$source: $!";
my $text = do { local $/; <$in> };
close($in);

for my $edit (
    [ 'Starting Xwayland on :(\d+)', 'Xwayland ready on :(\d+)' ],
    [ q{exec($sway_bin, '-d', '-c', $cfg)}, q{exec($sway_bin, '-c', $cfg)} ],
) {
    my ($from, $to) = @$edit;
    my $count = () = $text =~ /\Q$from\E/g;
    die "$source has '$from' $count times, expected once" if $count != 1;
    $text =~ s/\Q$from\E/$to/;
}
eval "#line 1 \"$source\"\n$text" or die $@;

1;
