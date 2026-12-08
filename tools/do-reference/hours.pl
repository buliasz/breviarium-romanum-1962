#!/usr/bin/perl
# Reference texts of the hours from Divinum Officium, for the conformance test of the rubrics-1962 engine.
#
# Usage: perl hours.pl <divinum-officium checkout> <yyyy-mm-dd> <hour>... > text
#
# Hours: Matutinum Laudes Prima Tertia Sexta Nona Vespera Completorium.
# It runs officium.pl of Divinum Officium (Rubrics 1960 - 1960, Latin only) and prints the hour as plain text:
#   '=== <date> <hour>' heads every hour, '--- ' + title heads every part of the hour,
#   then one line per line of text, with tags removed, entities decoded and white space collapsed.
use strict;
use utf8;

my ($do, $date, @hours) = @ARGV;
die "usage: hours.pl <divinum-officium checkout> <yyyy-mm-dd> <hour>...\n" unless $do && $date && @hours;
my ($y, $m, $d) = split /-/, $date;
my $officium = "$do/web/cgi-bin/horas/officium.pl";
binmode(STDOUT, ':encoding(utf-8)');

my %entity = (amp => '&', lt => '<', gt => '>', quot => '"', nbsp => ' ', emsp => ' ', ensp => ' ', thinsp => ' ');

for my $hour (@hours) {
  open(my $fh, '-|', $^X, $officium, "command=pray$hour", "date=$m-$d-$y", 'version=Rubrics 1960 - 1960',
    'lang1=Latin', 'lang2=Latin', 'content=1', 'votive=Hodie')
    or die "cannot run $officium\n";
  binmode($fh, ':encoding(utf-8)');
  local $/;
  my $html = <$fh>;
  close $fh;
  print "=== $date $hour\n";
  print text($html);
}

sub text {
  my $html = shift;
  $html =~ s/^Content-type:.*?\n\n//s;
  $html =~ s/.*?<H2 ID='[^']*top'>.*?<\/H2>//s;                 # the headline of the day and the title of the hour
  $html =~ s/<DIV ALIGN='right'><FONT SIZE='1'.*?<\/DIV>//gs;    # Top / Next links
  $html =~ s/<TR>/\n---/g;                                        # a new part of the hour
  $html =~ s/<br\s*\/?>|<P[^>]*>|<\/P>/\n/gi;
  $html =~ s/<[^>]*>//g;
  $html =~ s/&(\w+);/exists $entity{$1} ? $entity{$1} : "&$1;"/ge;
  $html =~ s/&#(\d+);/chr($1)/ge;
  my @out;
  for my $line (split /\n/, $html) {
    $line =~ s/\s+/ /g;
    $line =~ s/^ | $//g;
    next if $line eq '';
    push @out, $line =~ /^---/ ? '--- ' . substr($line, 3) =~ s/^ //r : $line;
  }
  join('', map {"$_\n"} @out);
}
