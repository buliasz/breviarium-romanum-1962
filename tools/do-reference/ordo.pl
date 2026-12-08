#!/usr/bin/perl
# Reference ordo from Divinum Officium, for the conformance test of the rubrics-1962 engine.
#
# Usage: perl ordo.pl <divinum-officium checkout> <from yyyy-mm-dd> <to yyyy-mm-dd> > ordo.tsv
#
# For every day it prints one tab-separated line:
#   date, office of the day (winner file), its rank line, commemorations of Lauds (files, '|'-separated),
#   office of Vespers (winner file, or the next day's), 1 or 3 (first or second Vespers),
#   commemorations of Vespers (the next day's marked 'next:'), the concurrence as Divinum Officium
#   words it, headline of the day.
# It loads the Perl code of Divinum Officium and calls its occurrence() and concurrence().
use strict;
no strict 'vars';
use utf8;
use FindBin;
use Time::Local;

my ($do, $from, $to) = @ARGV;
die "usage: ordo.pl <divinum-officium checkout> <from yyyy-mm-dd> <to yyyy-mm-dd>\n" unless $do && $from && $to;
my $bin = "$do/web/cgi-bin/horas";
chdir $bin or die "no $bin\n";
$FindBin::Bin = $bin;
unshift @INC, "$bin/..";
@ARGV = ('version=Rubrics 1960 - 1960');
binmode(STDOUT, ':encoding(utf-8)');

package main;
require DivinumOfficium::Main;
DivinumOfficium::Main->import(qw(liturgical_color));
require DivinumOfficium::Directorium;
DivinumOfficium::Directorium->import(qw(get_from_directorium dirge));
require DivinumOfficium::Date;
DivinumOfficium::Date->import(qw(ydays_to_date));
require DivinumOfficium::RunTimeOptions;
DivinumOfficium::RunTimeOptions->import(qw(check_version));
use CGI;
require "$bin/../DivinumOfficium/SetupString.pl";
require "$bin/horas.pl";
require "$bin/specials.pl";
require "$bin/horascommon.pl";
require "$bin/specmatins.pl";
require "$bin/../DivinumOfficium/dialogcommon.pl";
require "$bin/webdia.pl";
require "$bin/../DivinumOfficium/setup.pl";
require "$bin/monastic.pl";

our $q = new CGI;
getini('horas');
loadsetup('');
set_runtime_options('general');
set_runtime_options('parameters');
our $version = 'Rubrics 1960 - 1960';
our $dioecesis = 'Generale';
our $lang1 = 'Latin';
our $votive = 'Hodie';
our $missa = 0;

my ($fy, $fm, $fd) = split /-/, $from;
my ($ty, $tm, $td) = split /-/, $to;
my $t = timegm(0, 0, 12, $fd, $fm - 1, $fy);
my $end = timegm(0, 0, 12, $td, $tm - 1, $ty);

for (; $t <= $end; $t += 86400) {
  my @g = gmtime($t);
  %setupstring_caches_by_version = ();    # conditions depend on the date: load every file afresh, as one page does
  our ($day, $month, $year) = ($g[3], $g[4] + 1, $g[5] + 1900);
  our ($winner, $commemoratio, $commemoratio1, $commune, $scriptura, $cwinner) = ('') x 6;
  our (%winner, %commemoratio, %commemoratio1, %commune, %scriptura) = ();
  our (@commemoentries, @ccommemoentries);
  our ($C10, $chantTone, $rank, $vespera, $cvespera) = ('C10', '', 0, 0, 0);
  # state that the Perl code keeps between calls: a page of Divinum Officium starts without it
  our ($comrank, $sanctoraloffice, $tvesp, $svesp, $initia, $laudesonly, $commemorated, $octvespera) = (0) x 8;
  our (@trank, @srank, %tempora, %saint) = ();
  our $dayofweek = day_of_week($day, $month, $year);
  our @dayname = (getweek($day, $month, $year, 0, 0), '', '');
  # the variant of the office of Our Lady on Saturday, as precedence() sets it
  $C10 = 'C10'
    . (($dayname[0] =~ /Adv/i) ? 'a'
    : ($month == 1 || ($month == 2 && $day == 1)) ? 'b'
    : ($dayname[0] =~ /(Epi|Quad)/i) ? 'c'
    : ($dayname[0] =~ /Pasc/i) ? 'Pasc'
    : '');

  our $hora = 'Laudes';
  occurrence($day, $month, $year, $version, $dioecesis, 0);
  %winner = %{officestring($lang1, $winner, 0)};
  my ($h1, $h2) = split(/\s*~\s*/, setheadline());
  my @lauds = ($winner, $winner{Rank}, join('|', @commemoentries));
  s/\s+/ /g for @lauds;

  $hora = 'Vespera';
  @dayname = (getweek($day, $month, $year, 0, 0), '', '');
  concurrence($day, $month, $year, $version, $dioecesis);
  (my $verdict = $dayname[3]) =~ s/.*?(Vespera|A capitulo)/$1/s;
  $verdict = '' unless $verdict =~ /Vespera|A capitulo/;
  my @vespers = ($winner, $vespera, join('|', @commemoentries, map {"next:$_"} @ccommemoentries), $verdict);
  s/\s+/ /g for @vespers;

  print join("\t", sprintf('%04d-%02d-%02d', $year, $month, $day), @lauds, @vespers, "$h1, $h2"), "\n";
}
