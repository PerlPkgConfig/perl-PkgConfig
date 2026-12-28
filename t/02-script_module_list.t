use strict;
use warnings;
use Test::More;
use FindBin;
use File::Spec;
use File::Temp qw(tempdir);

my $dir = tempdir(CLEANUP => 1);
local $ENV{PKG_CONFIG_PATH} = $dir;
local $ENV{PKG_CONFIG_LIBDIR} = $dir;
local $ENV{PKG_CONFIG_NO_OS_CUSTOMIZATION} = 1;

sub write_pc {
    my ($name, $version, $lib) = @_;
    open my $fh, '>', File::Spec->catfile($dir, "$name.pc") or die $!;
    print $fh "Name: $name\nDescription: Test package\nVersion: $version\nLibs: -l$lib\n";
    close $fh or die $!;
}

write_pc('alpha', '1.2.3', 'alpha');
write_pc('beta', '2.3.4', 'beta');
write_pc('space name', '3.4.5', 'spaced');
my $nested = File::Spec->catdir($dir, 'space dir');
mkdir $nested or die $!;
write_pc(File::Spec->catfile('space dir', 'module'), '1.0', 'nested');

my $script = File::Spec->catfile($FindBin::Bin, '..', 'lib', 'PkgConfig.pm');

sub check_libs {
    my ($exit, $flags, @packages) = @_;
    open my $fh, '-|', $^X, $script, '--env-only', '--libs',
        '--silence-errors', @packages or die $!;
    local $/;
    my $out = <$fh>;
    close $fh;
    my $status = $?;
    $out = '' unless defined $out;
    $out =~ s/\s+$//;
    my $description = join ' ', map { "[$_]" } @packages;
    is $status, 256 * $exit, "$description exit";
    is $out, $flags, "$description flags";
}

check_libs(0, '-lalpha', 'alpha');
check_libs(0, '-lalpha -lbeta', 'alpha', 'beta');
check_libs(0, '-lalpha -lbeta', 'alpha > 0.1', 'beta');
check_libs(0, '-lspaced', 'space name');
check_libs(0, '-lspaced', 'space name >= 3.0');
check_libs(0, '-lnested', File::Spec->catfile('space dir', 'module'));

check_libs(0, '-lalpha -lbeta', 'alpha beta');
check_libs(0, '-lalpha -lbeta', 'alpha > 0.1 beta');
check_libs(1, '', 'alpha > 0.1 missing');
check_libs(1, '', 'alpha > 9.9 beta');
check_libs(0, '-lalpha -lbeta', 'alpha >= 1.0 beta >= 2.0');
check_libs(1, '', 'beta >= 2.0 alpha >= 2.0');
check_libs(0, '-lalpha -lbeta', 'alpha', 'beta >= 2.0');
check_libs(1, '', 'beta', 'alpha >= 2.0');

done_testing();
