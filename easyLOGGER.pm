package easyLOGGER.pm;

my $VERSION = '1.0';

require 5.001;
#require strict;
#require warnings;
require Exporter;

@ISA    = qw/Exporter/;
@EXPORT = qw/
	XMLGetIT
	readfile
	writefile
	FileCompare
	FileSize
	printIT
	set_pwd
	log_event
	make_time
	get_time
	make_stamp
	dt_stamp
	dts_stamp
	d_stamp
	t_stamp
	ts_stamp
	m_stamp
	make_directory
	/;

my $LOG_DIR = './logs';

my @TMP		= $main::0 =~ /(?:\/|\\)?([^\\\/]+)(?:\.\w{2,3})$/i;
my $PARENT 	= $TMP[0] || "UNKNOWN";

return 1;

#####################################
### < < < - Sub Functions - > > > ###
#####################################
sub printIT
{
	my $OBJECT	= $_[0] || return 0;
	use Data::Dumper;
	print Dumper($OBJECT);
	return 1;
}

sub XMLGetIT
{
	my $OBJECT	= $_[0] || return 0;
	my $NAME	= $_[1] || 0;
	my $VALUE	= $_[2] || 0;
	my $STEP	= $_[3] || 0;
	my $ret		= [];

	if ( ref($OBJECT) =~ m/ARRAY/i )
	{
#printf("%s%-10s [%s]\n", ( "\t"x$STEP ), $OBJECT, ref($OBJECT) );
		foreach my $element ( @$OBJECT )
		{
			if( ref($element) =~ m/(?:ARRAY|HASH)/i )
			{
				my $ret0 = XMLGetIT( $element, $NAME, $VALUE, ( $STEP + 1 ) );
				if ( $ret0 )
				{
					if( ref($ret0) =~ m/ARRAY/i && scalar(@$ret0) <= 1)
					{
						push( @$ret, $ret0->[0] ) if( $ret0->[0] );
#						$ret = $ret0->[0];
					}
					else
					{
						push( @$ret, $ret0 ) if( scalar(@$ret0) >= 1);
					}
				}
#				push( @$ret, @$ret0 ) if( $ret0 );
			}
			else
			{
				push( @$ret, $element ) if( $element );
#printf("%s%-10s\n", ( "\t"x$STEP ), $element );
			}
		}
	}

	if ( ref($OBJECT) =~ m/HASH/i )
	{
		foreach my $key ( sort keys %{ $OBJECT } )
		{
#printf("%s%-10s = %s [%s]\n", ( "\t"x$STEP ), $key, $OBJECT->{$key}, ref($OBJECT->{$key}) );
			if( ref( $OBJECT->{$key} ) =~ m/ARRAY|HASH/i && ref( $OBJECT->{$key}->[0] ) =~ m/ARRAY|HASH/i )
			{
				my $ret0 = XMLGetIT( $OBJECT->{$key}, $NAME, $VALUE, ( $STEP + 1 ) );
				if ( $ret0 )
				{
					if( ref($ret0) =~ m/ARRAY/i && scalar(@$ret0) == 1)
					{
						push( @$ret, $ret0->[0] ) if($ret0->[0]);
#						$ret = $ret0->[0];
					}
					else
					{
						push( @$ret, $ret0 ) if( scalar(@$ret0) >= 1);
					}
				}
			}
			else
			{
				if ( $NAME && !$VALUE )
				{
					if ( $key =~ m/^$NAME$/i )
					{
						push( @$ret, $OBJECT );
					}
				}
				elsif ( $NAME && $VALUE )
				{			
					if ( ref( $OBJECT->{$key} ) =~ m/ARRAY/i )
					{
						foreach my $value ( @{$OBJECT->{$key}} )
						{
							if ( $key =~ m/^$NAME$/i && $value eq $VALUE )
							{
#printf("%s%-10s = %s [%s]\n", ( "\t"x$STEP ), $key, $value, ref($value) );
								push( @$ret, $OBJECT );
								last;
							}
						}
					}
					else
					{
						if ( $key =~ m/^$NAME$/i && $OBJECT->{$key} eq $VALUE )
						{
#printf("%s%-10s = %s [%s]\n", ( "\t"x$STEP ), $key, $OBJECT->{$key}, ref($OBJECT->{$key}) );
							push( @$ret, $OBJECT );
							last;
						}
					}
				}
				else
				{
					push( @$ret, $OBJECT );
				}
			}
		}
	}
#printf("%s%-10s [%s]\n", ( "\t"x$STEP ), $OBJECT, ref($OBJECT) );
	if( ref($ret) =~ m/ARRAY/i && scalar(@$ret) == 1 &&  ref($ret->[0]) =~ m/ARRAY/i )
	{
		return $ret->[0];
	}
	else
	{
		return $ret;
	}
}

sub readfile
{
	my $filename	= $_[0] || return 0;
	my $contents	= [];

	if ( open( LOG_RET, "<".$filename ) )
	{
		while ( my $line = <LOG_RET> )
		{
			push( @$contents, $line );
		}
		close( LOG_RET );
	}
	else
	{
		log_event( $PARENT, "[WARN] - 404 FILE NOT FOUND: '$filename'" );
	}
	return $contents;
}

sub writefile
{
	my $filename	= $_[0] || return 0;
	my $contents	= $_[1] || return 0;
	my $snapshot	= $_[2] || 0;
	my $ret = 0;

	if( -s $filename && $snapshot )
	{
		log_event( $PARENT, "[WARN] - SNAPSHOT '$filename' already exists." );
		return 1;
	}

	$filename .= '.tmp' unless( $snapshot );
	if ( open( LOG_RET, ">".$filename ) )
	{
		if( ref($contents) eq 'ARRAY' )
		{
			print LOG_RET @$contents;
		}
		else
		{
			print LOG_RET $contents;
		}
		close( LOG_RET );
		$ret = 1;
	}

	return $ret;
}

sub FileCompare
{
	if( ref( $_[0] ) eq 'Win32::OLE' )
	{
		my $IEDoc 		= shift( @_ );
	}
	my $f0  		= $_[0] || return 0;
	my $f1  		= $_[1] || return 0;
	my $ret 		= 0;
	$f0 =~ s/\//\\/gi;
	$f1 =~ s/\//\\/gi;
	my $_FC = `FC "$f0" "$f1"`;
	$ret = 1 if( $_FC =~ /^FC: no differences encountered/img );
	my ( $report ) = $f0 =~ /([^\/\\]+)(?:\.[a-z]{3})+$/i;
	my $STATUS = ($ret)?('PASSED'):('FAILED');
	log_event( $PARENT, "File Compare: [$STATUS] '$report'." ) if( $ret != 1 );
	return $ret;
}

sub FileSize # ( $path_filename )
{
	my $path_filename = $_[0];
	my $size = -s $path_filename;
	return $size;
}

sub set_pwd
{
    $LOG_DIR = shift;
}

sub log_event # event; string to log;
{
    my $file        = lc($_[0]);
    my $event       = $_[0];
    my $strng       = $_[1];
	my $prnt        = ( ( defined( $_[2] ) ) ? ( $_[2] ) : ( 1 ) );

	$file =~ s/[^\w\&%'`\-\@{}~!#\(\)&_\^\+,\.=\[\]]/ /g;
	my $slash = (($LOG_DIR=~/.+\/$/i)?(''):('/'));

	my $DIR = $LOG_DIR . $slash . d_stamp();
    $file =~ s/ /_/ig;

    warn "WARNING:: Log directory does not exist and could not be created.\n" if( !make_directory($DIR) );
    open( EVENT_LOG, ">> ".$DIR."/".$file."_".d_stamp().".log" ) or die "Can't Open Log file: logs/".$file."_".d_stamp().".log  MODE: read.\n";
    print EVENT_LOG "".dt_stamp()." [".$event."] - ".$strng."\n";
    print "".dt_stamp()." [".$event."] - ".$strng."\n" if($prnt);
    close( EVENT_LOG );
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
        my @tmp_dir = split( /\/|\\/, $log_dir );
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
sub make_time #Optional Time Off Set
{
    my @TIME;
    my $offset 	= $_[0] || '0';
# my ( $sec, $min, $hour, $mday, $mon, $year, $wday, $yday, $isdst ) = localtime( time - 86400 );
    ( @TIME ) 	= localtime( $offset );
    $TIME[0] 	= (($TIME[0] < 10 ) ? "0":"").$TIME[0];
    $TIME[1] 	= (($TIME[1] < 10 ) ? "0":"").$TIME[1];
    $TIME[2] 	= (($TIME[2] < 10 ) ? "0":"").$TIME[2];
    $TIME[3] 	= (($TIME[3] < 10 ) ? "0":"").$TIME[3];
    $TIME[4]++;
    $TIME[4] 	= (($TIME[4] < 10 ) ? "0":"").$TIME[4];
    $TIME[5]   += 1900;
    return \@TIME;
}

sub get_time #Optional Time Off Set
{
    my @TIME;
    my $offset = ( ( defined( $_[0] ) && $_[0] =~ /^\-?\d+$/ )?( $_[0] ):( '0' ) );
# my ( $sec, $min, $hour, $mday, $mon, $year, $wday, $yday, $isdst ) = localtime( time - 86400 );
    ( @TIME ) = localtime( time + $offset );
    $TIME[0] = (($TIME[0] < 10 ) ? "0":"").$TIME[0];#sec
    $TIME[1] = (($TIME[1] < 10 ) ? "0":"").$TIME[1];#min
    $TIME[2] = (($TIME[2] < 10 ) ? "0":"").$TIME[2];#hour
    $TIME[3] = (($TIME[3] < 10 ) ? "0":"").$TIME[3];#mday
    $TIME[4]++;
    $TIME[4] = (($TIME[4] < 10 ) ? "0":"").$TIME[4];#mon
    $TIME[5]+= 1900;#year
    return \@TIME;
}

sub dts_stamp
{
	my $FORMAT 	= 'Ymd_His'; 
	my $OFFSET 	= '0' || $_[0];
	return dt_stamp( $OFFSET, $FORMAT );
#    my $ret = $array_ref->[5].$array_ref->[4].$array_ref->[3]."_".$array_ref->[2].$array_ref->[1].$array_ref->[0];
}

sub dt_stamp  
{
	my @mons = ( '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec' );
	my @monf = ( '', 'January', 'Febuary', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December' );
	my @days = ( 'Sun', 'Mon', 'Tus', 'Wed', 'Thu', 'Fri', 'Sat' );
	my @dayf = ( 'Sunday', 'Monday', 'Tuseday', 'Wednesday', 'Thursday', 'Friday', 'Saturday' );
	my $FORMAT 	= 'Ymd H:i:s'; 
	my $OFFSET 	= '0';
	my $TIME  	= {};

	foreach my $param ( @_ )
	{
		next unless ( $param );
		$FORMAT 	= $param if( $param =~ m/[yYFMmdDlHhAais]+/o );
		$OFFSET	 	= $param if( $param =~ m/^\-?\d+$/iso );
#print "DT_STAMP: PARAM: $param\tFORMAT: $FORAMAT\t OFFSET: $OFFSET\n";
	}

	my $array_ref = get_time( $OFFSET );

# my ( $sec, $min, $hour, $mday, $mon, $year, $wday, $yday, $isdst ) = localtime( time - 86400 );
# Year  Y = 4 digit; y = 2 digit;
# Month F = full; M = abrv.; m = 2 digit padded;
# DoM   d = Day of Month padded;
# DoW   D = Day of week full; l = day of week abrv.;
# Hour  H = 24hr padded; h = 12hr padded;
# AM/PM A = AM/PM; a = am/pm;
# Min.  i = padded;
# Sec.  s = padded;

	$TIME->{'Y'} 	= $array_ref->[5];
	$TIME->{'y'} 	= $array_ref->[5];
	$TIME->{'F'} 	= $monf[$array_ref->[4]];
	$TIME->{'M'} 	= $mons[$array_ref->[4]];
	$TIME->{'m'} 	= $array_ref->[4];
	$TIME->{'d'} 	= $array_ref->[3];
	$TIME->{'D'} 	= $dayf[$array_ref->[6]];
	$TIME->{'l'} 	= $days[$array_ref->[6]];
	$TIME->{'H'} 	= $array_ref->[2];
	$TIME->{'h'} 	= ( $array_ref->[2] > 12 )?( $array_ref->[2] ):( sprintf('%02d', ( $array_ref->[2] - 12 ) ) );
	$TIME->{'A'} 	= ( $array_ref->[2] > 12 )?('PM'):('AM ');
	$TIME->{'a'} 	= ( $array_ref->[2] > 12 )?('pm'):('am ');
	$TIME->{'i'} 	= $array_ref->[1];
	$TIME->{'s'} 	= $array_ref->[0];
	
	my $ret = $FORMAT;
#	print "RET: $ret\n";
	$ret =~ s/([yYFMmdDlHhAais])/$TIME->{$1}/gos;
    return $ret;
}

#sub dt_stamp
#{
#   my $array_ref = get_time($_[0]);
#    my $ret = $array_ref->[5].$array_ref->[4].$array_ref->[3]." ".$array_ref->[2].":".$array_ref->[1].":".$array_ref->[0];
#    return $ret;
#}

sub d_stamp
{
	my $FORMAT 	= 'Ymd'; 
	my $OFFSET 	= '0' || $_[0];
	my $ret 	= dt_stamp( $OFFSET, $FORMAT );
#	print "D_STAMP: $ret\n";
#    my $ret = $array_ref->[5].$array_ref->[4].$array_ref->[3];
	return $ret;
}

sub t_stamp
{
	my $FORMAT 	= 'H:i'; 
	my $OFFSET 	= '0' || $_[0];
	return dt_stamp( $OFFSET, $FORMAT );
#    my $ret = "".$array_ref->[2].":".$array_ref->[1];
}

sub ts_stamp
{
	my $FORMAT 	= 'His'; 
	my $OFFSET 	= '0' || $_[0];
	return dt_stamp( $OFFSET, $FORMAT );
#    my $ret = "".$array_ref->[2].$array_ref->[1].$array_ref->[0];
}

sub make_stamp
{
    my $array_ref = make_time($_[0]);
    my $ret = sprintf("%4d-%02d-%02d %02d:%02d:%02d", $array_ref->[5], $array_ref->[4], $array_ref->[3], $array_ref->[2], $array_ref->[1], $array_ref->[0] );
    return $ret;
}

sub m_stamp
{
	my $FORMAT 	= 'l, d M Y H:i:s '; 
	my $OFFSET 	= '0' || $_[0];
	my $ret 	= dt_stamp( $OFFSET, $FORMAT );
#	my $ret = $day[$array_ref->[6]].", ".$array_ref->[3]." ".$month[$array_ref->[4]]." ".$array_ref->[5]." ".$array_ref->[2].":".$array_ref->[1].":".$array_ref->[0]." -0800 (PDT)";
# 	"Mon, 16 Jul 1979 16:45:20 +1000"
    return $ret." -0800 (PDT)";
}

__END__

=head1 NAME

AES - Perl implamentation of the AES algorithm.

=head1 SYNOPSIS

    use LOGGER;
    aesresp( token, password )

=head1 DESCRIPTION

This module does some crazy TZS inspired AES encryption.

=cut