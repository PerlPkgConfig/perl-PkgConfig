use strict;
use warnings;
use lib 't/lib';
use PkgConfig::Path 't/data/gh65';
use Test::More;
use PkgConfig;

my $pkg = PkgConfig->find('gdal');
is $pkg->pkg_version, '3.11.0', 'expand uppercase variable in Version';
is $pkg->pkg_description, 'GDAL 3.11.0', 'expand within Description';
is scalar $pkg->get_var('config_version'), 'other', 'variable names are case sensitive';
is scalar $pkg->get_var('CONFIG_VERSION'), '3.11.0', 'look up original spelling';
is_deeply [$pkg->get_ldflags], ['-L/opt/gdal/lib', '-lgdal'], 'expand nested library flags';
is_deeply [$pkg->get_cflags], ['-I/opt/gdal/include'], 'expand indirect prefix';

my $override = PkgConfig->find('gdal', VARS => { CONFIG_VERSION => '3.12.0' });
is $override->pkg_version, '3.12.0', 'honor an uppercase override';

done_testing;
