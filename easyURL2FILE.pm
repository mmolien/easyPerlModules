package easyURL2FILE;

my $VERSION = '1.0';

require 5.001;
require strict;
require warnings;
require Exporter;

@ISA    = qw/Exporter/;
@EXPORT = qw/get_file/;

return 1;

#####################################
### < < < - Sub Functions - > > > ###
#####################################

sub get_file
{
	use LWP::UserAgent;
	my $ua = new LWP::UserAgent;
	$ua->agent("WebDL/0.1 " . $ua->agent);

	my $remote_file	= $_[0];
	my $local_file	= $_[1];

	my ( $local_dir ) = $local_file =~/^(.*)(\/|\\)[^\/\\]+$/i;

	make_directory($local_dir);

	my $req = new HTTP::Request( GET=>$remote_file );
	$req->content_type('application/x-www-form-urlencoded');
	$req->content('');

	my $res = $ua->request($req, $local_file);

	if ($res->is_success)
	{
#		print "Download Succeeded.\n"
		return [ 1, $res->code ];
	}
	else
	{
#		warn "Return Code:".$res->code."\n";
#		warn "Error Message:".$res->content."\n";
#		warn $!."\n";
#		print "Download Failed.\n";
		return [ 0, $res->code ];
	}
	return [ 0, $res->code ];
}

sub make_directory
{
    my $log_dir = shift;

    if ( opendir(DL_DIR, $log_dir ) )
    {
#       print "FOUND DIR: ".$log_dir."\n";
        closedir( DL_DIR );
        return 1;
    }
    elsif( mkdir( $log_dir, 0777 ) )
    {
        return 1;
    }
    else
    {
        my @tmp_dir = split( /\//, $log_dir );
        my $make_dir ='';
        my $my_slash ='';
        foreach my $dir (@tmp_dir)
        {
            $make_dir .=$my_slash.$dir;
            $my_slash ='/';
            if ( opendir(DL_DIR, $make_dir ) )
            {
                closedir( DL_DIR );
                next;
            }
            elsif( mkdir( $make_dir, 0777 ) )
            {
                #print "MADE DIR: ".$make_dir."\n";
                next;
            }
            else
            {
                warn "MKDIR FAILED: ".$make_dir."\n";
                return 0;
            }
        }
        return 1;
    }
    return 0;
}

### < < < - Numeric Time Stamp For Previous Day - > > > ###
### < < < - By : Mike M. (Mustafa) 11.01.1999 - > > > ###
### - Getting Time - ###
sub get_time #Optional Time Off Set
{
    my @TIME;
    my $offset = ( ( defined( $_[0] ) && $_[0] =~ /^\-?\d+$/ )?( $_[0] ):( '0' ) );
# my ( $sec, $min, $hour, $mday, $mon, $year, $wday, $yday, $isdst ) = localtime( time - 86400 );
    ( @TIME ) = localtime( time + $offset );
    $TIME[0] = (($TIME[0] < 10 ) ? "0":"").$TIME[0];
    $TIME[1] = (($TIME[1] < 10 ) ? "0":"").$TIME[1];
    $TIME[2] = (($TIME[2] < 10 ) ? "0":"").$TIME[2];
    $TIME[3] = (($TIME[3] < 10 ) ? "0":"").$TIME[3];
    $TIME[4]++;
    $TIME[4] = (($TIME[4] < 10 ) ? "0":"").$TIME[4];
    $TIME[5]+= 1900;
    return \@TIME;
}

sub dt_stamp
{
    my $array_ref = get_time($_[0]);
    my $ret = $array_ref->[5].$array_ref->[4].$array_ref->[3]." ".$array_ref->[2].":".$array_ref->[1].":".$array_ref->[0];
    return $ret;
}

sub d_stamp
{
    my $array_ref = get_time($_[0]);
    my $ret = $array_ref->[5].$array_ref->[4].$array_ref->[3];
    return $ret;
}

sub t_stamp
{
    my $array_ref = get_time($_[0]);
    my $ret = "".$array_ref->[2].":".$array_ref->[1];
    return $ret;
}

sub m_stamp
{
	my @month = ( '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec' );
	my @day = ( 'Sun', 'Mon', 'Tus', 'Wed', 'Thu', 'Fri', 'Sat' );
	my $array_ref = get_time($_[0]);
    my $ret = $day[$array_ref->[6]].", ".$array_ref->[3]." ".$month[$array_ref->[4]]." ".$array_ref->[5]." ".$array_ref->[2].":".$array_ref->[1].":".$array_ref->[0]." -0800 (PDT)";
#"Mon, 16 Jul 1979 16:45:20 +1000"

    return $ret;
}

__END__

=head1 NAME

Url to File - Downloads a specified web resource via http to a local file..

=head1 SYNOPSIS

    use URL2FILE;
    get_file( <URL> , <localdir and file name> );

=head1 DESCRIPTION

=cut