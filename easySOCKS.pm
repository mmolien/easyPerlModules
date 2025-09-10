package easySOCKS;

my $VERSION = '1.0.1';

require 5.001;
#require strict;
#require warnings;
require Exporter;
use IO::Socket::INET;
#use LOGGER;
#require LWP::UserAgent;

@ISA    = qw/Exporter/;
@EXPORT = qw/
	ExecRequest
	get_file
	do_query
	RunRequst
	set_cookie
	eat_cookie
	set_authorization
	clear_authorization
	set_timeout
	clear_time
	/;
	
my $HEADERS = {
	'Accept'			=> '*/*',
	'Accept-Language'	=> 'en-us',
	'User-Agent'		=> 'Mozilla/4.0 (compatible; MSIE 7.0; Windows NT 5.1; .NET CLR 1.1.4322; .NET CLR 2.0.50727)',
	'UA-CPU'			=> 'x86',
	'Host'				=> 'localhost',
#	'Connection'		=> 'Keep-Alive',
	'Connection'		=> 'Close',
	'Content-Type'		=> 'application/x-www-form-urlencoded',
	'Content-Length'	=> '0',
	'Referer'			=> 'http://localhost/',
	'Pragma'			=> 'no-cache',
};

my $COOKIE_JAR 	= {
	'host'=>['',''],
};

my $AUTH64 			= '';
my $USE_COOKIES 	= 1;
my $TIME_OUT		= 60;

return 1;

#####################################
### < < < - Sub Functions - > > > ###
#####################################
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

sub ExecRequest # Requires Global: $HEADERS, $COOKIE_JAR
{
	my $URL 		= $_[0] || return 0;
	my $REQUEST		= $_[1] || '';
	my $Params 		= $_[2] || [];
	my $ret 		= 0;

	if ( $REQUEST eq '' )
	{
		$URL 		= replacer( $URL, $Params );
	}
	else
	{
		$REQUEST 	= replacer( $REQUEST, $Params );
	}
	
	$ret	= do_query( $URL, $HEADERS, $REQUEST );
	return $ret;
}

sub RunRequst # Requires Global: $HEADERS, $COOKIE_JAR
{
	my $Req 		= $_[0] || return 0;
	my $REQ_XML		= $_[1] || return 0;
	my $Params 		= $_[2] || [];
	my $ret 		= 0;
	my $i 			= ( $REQ_XML->{$Req}->[1] eq '' )?('0'):('1');
	my $request = replacer( $REQ_XML->{$Req}->[$i], $Params );
#	my $request = replacer( $REQ_XML->{$Req}->[1], $Params );
#	print "Request: $request\n".$REQ_XML->{$Req}->[1]."\n";
	$ret 		= do_query( $REQ_XML->{$Req}->[0], $HEADERS, $request ) if( $i == 1 );
	if( $i == 0 )
	{
#		print "LOOOOOOK HERE:  ".$request."\n";
		$ret 		= do_query( $request, $HEADERS );
	}

	return $ret;
}

sub replacer
{
	my $STR 	= $_[0] || return 0;
	my $aRef 	= $_[1] || return 0;

	foreach my $rep ( @$aRef )
	{
		$rep = '' unless($rep);
		$STR =~ s/%%/$rep/im;
	}
	return $STR;
}

sub set_authorization
{
	use MIME::Base64::Perl;
	my $Username	= $_[0] || '';
	my $Password	= $_[1] || '';
	$AUTH64			= 'Basic ' . encode_base64($Username.":".$Password);
	$AUTH64 =~ s/[\r\n]*//gi;
	return $AUTH64;
}

sub clear_authorization
{
	$AUTH64 = '';
	delete( $HEADERS->{'Authorization'} );
}

sub set_cookie
{
	my $host 	= $_[0] || 'localhost';
	my $cookie 	= $_[1] || '';
	
	push( @{$COOKIE_JAR->{$host}}, $cookie );
	return 1;
}

sub eat_cookie
{
	my $host 	= $_[0] || $HEADERS->{'Host'};
	delete( $COOKIE_JAR->{$host} );
	return 1;
}

sub get_file #$URL, $LocalFile; \%HEADERS, $package
{
	use LWP::UserAgent;
	my $remote_file	= $_[0];
	my $local_file	= $_[1];
	my $phead_hash	= $_[2] || {};
	my $post_data	= $_[3] || undef;
	my ( $local_dir ) = $local_file =~/^(.*)(\/|\\)[^\/\\]+$/i;
	make_directory($local_dir);
	
	my $METHOD 	= ( $post_data ) ? 'POST' : 'GET' ;

	my $packet = make_package( $remote_file, $phead_hash, $post_data );
	my $hdrs = new HTTP::Headers(%{$_[2]});
	my $req = new HTTP::Request( $METHOD, $remote_file, $hdrs, $post_data );
	my $ua = new LWP::UserAgent;
#&LOGGER::printIT( $req );
	my $res = $ua->request( $req, $local_file );

	return [ 1, $res->code, $packet, $res ] if ($res->is_success);
	return [ 0, $res->code, $packet, $res ];
#	return [ $packet, $head, $body, $wrtlen ];

}

sub do_query #$URL; \%HEADERS, $package
{
	my $url 	= $_[0] || return 0;
	my $hdr 	= $_[1] || 0;
	my $pkg 	= $_[2] || 0;
	
	my $packet = make_package( $url, $hdr, $pkg );
#	print $packet."\n";
	$packet .= "\r\n\r\n" if( $packet !~ m/\r?\n\r?\n$/iso);
#log_event("MYSOCKS", "Opening Socket.");
	my $SOCK = open_socket($url);
#log_event("MYSOCKS", "Sending Socket. [".$SOCK->timeout()."]");
	my $stat = send_socket($SOCK, $packet);
#log_event("MYSOCKS", "Receiving Socket. [".$SOCK->timeout()."]");
	my $data = recv_socket($SOCK);
#log_event("MYSOCKS", "Closing Socket. [".$SOCK->timeout()."]");
	close_socket($SOCK);

	my ( $head, $body ) = split( /\r?\n\r?\n/, $data, 2 );

#log_event("MYSOCKS", "Reading Socket.");
	my $hHEADERS = read_headers( $head );
	if( $hHEADERS->{'Set-Cookie'} && $USE_COOKIES )
	{	
#log_event("MYSOCKS", "Baking Cookie.");
		set_cookie( $HEADERS->{'Host'}, $_ ) foreach @{$hHEADERS->{'Set-Cookie'}};
	}
#	printf ("%s\n%s\n%s\n%s\n", $packet, ('='x32), $head, ('='x32) );
	return [ $packet, $head, $body ];
}

sub read_headers
{
	my $head 	= $_[0] || return {};
	my $ret 	= {};

	my @headers = split('\n\r?', $head );
	foreach my $header ( @headers )
	{
		next if( $header !~ m/^[a-z\-]+\:.+$/i );
		my @header_row = $header =~ /^([a-z\-]+)\:\s([^\;]+)(?:\;\sPath=.+)?$/i;
#		print @header_row, "\n";
		next unless( scalar(@header_row) > 1 );
		push( @{ $ret->{ $header_row[0] } }, $header_row[1] );
	}
	return $ret;
}

sub open_socket #($url)
{
	my $url	= $_[0] 	|| return 0;
    my $sh  = undef;
	my ( $proto, $dns, $port ) = $url =~ /^([a-z]{3,5}):\/\/([^\/\:]+)(?:\:(\d+)\/)?(?:\/[^\?\#]+)?/i;
	$proto	= $proto 	|| 'http';
	$dns	= $dns 		|| 'localhost';
   	$port 	= $port		|| getservbyname($proto, 'tcp');


#    if ( $sh = IO::Socket::INET->new( PeerAddr=>$dns, PeerPort=>$port, Proto=>'tcp', Timeout=>5, Reuse=>0 ) )
    if ( $sh = IO::Socket::INET->new( PeerAddr=>$dns, PeerPort=>$port, Proto=>'tcp' ) )
    {
		my $temp = 1;
#		ioctl ($sh, 0x8004667E, \$temp); #unblocks windows??.
		$sh->blocking(0);
        return ( $sh );
    }
    else
    {
        warn( 'SOCKET', "[FAILED] Connect to: $dns:$port [$?] - $!\n" );
        return 0;
    }     
}

sub send_socket
{
	my $sh	= $_[0] || return 0;
	my $pkg	= $_[1] || return 0;

	my $sent = 0;

    $sent = $sh->send( $pkg, 0 );

	if ( $sent != length( $pkg ) )
	{
		warn( 'SOCKET', "[FAILED] SEND PACKET:\t".$sent." of ".length( $pkg )." bytes sent." );
		return 0;
	}

    return 1;
}

sub recv_socket # blocks and returns one full message from socket
{
    my $sh  	= $_[0] || return 0;  
    my $ln  	= 1024;
    my $bf  	= '';
    my $rt 		= '';
    my $out 	= ( time() + ( $TIME_OUT * 60 ) );
	
    while ( $sh->connected )
    {
		my $sock_address = recv( $sh, $bf, $ln, 0 );
#print "{\n$bf\n}\n";
        $rt .= $bf;
#		last unless ($sock_address);
		last if( 0 == length($bf) && length($rt) > 0 );
		last if( $out < time() );
	}
#	log_event("MYSOCKS", "Return: [".length($rt)."]");
    return $rt;
}

sub close_socket
{
	my $sh = $_[0] || return 0;
	close($sh) || return 0;
	return 1;
}

sub set_timeout
{
	my $minutes = $_[0] || 5;
	$minutes = 5 if( $minutes !~ m/^\d+$/ || $minutes <= 0 );
	$TIME_OUT	= $minutes;
}

sub clear_time
{
	$TIME_OUT = 60;
}

sub make_package
{
	my $url		= $_[0];
	$url 		=~ s/\s*$//ios;
	my $head	= $_[1] || $HEADERS;
	my $data	= $_[2] || 0;
	my $METHOD 	= ( ($data) ? "POST":"GET" );
#	print "DATA: $data [$METHOD]\n";
#	my ( $PROTO, $DNS, $FILEPATH ) = $url =~ /^([a-z]{3,5}):\/\/([^\/]+)(\/[^\?\#]+)?/i;
	my ( $PROTO, $DNS, $FILEPATH, $PARAMS ) = $url =~ /^([a-z]{3,5}):\/\/([^\/]+)(\/[^\?\#]+)?([\?\#].+)?$/i;
	$FILEPATH = '/' if(!$FILEPATH);
	my $LENGTH = 0;
	if( defined($data) && length($data) > 0 && $data !~ m/^0$/iso )
	{
		$data	=~ s/\r?\n$//;
		$LENGTH = length($data);
	}

#	$head->{'Connection'}		= 'Close',
	$head->{'Host'} 			= $DNS;
#	$head->{'User-Agent'}		= 'Mozilla/4.0 (compatible; MSIE 7.0; Windows NT 5.1; .NET CLR 1.1.4322; .NET CLR 2.0.50727)',
	$head->{'Content-Length'}	= $LENGTH;
	$head->{'Content-Type'}		= 'application/x-www-form-urlencoded' if( !exists($head->{'Content-Type'}) && $LENGTH );
	$head->{'Cookie'} 			= join( '; ', @{$COOKIE_JAR->{ $head->{'Host'} }} ) if( $COOKIE_JAR->{ $head->{'Host'} } );
	$head->{'Authorization'} 	= $AUTH64 if ( $AUTH64 );
	$AUTH64 = '' if ( $AUTH64 );
	$HEADERS = $head;
	
	my $image   = '(gif|jpeg|jpg|png|ai|ico|tif)';
	my $movie   = '(mov|mpg|mp3|mpeg|avi|asf|wmv)';
	my $archv   = '(zip|tar|gz|tgz|rar|arj|rpm|jar)';
	my $exec    = '(exe|js|class|css|pdf)';

	$METHOD = 'HEAD' if( defined($FILEPATH) && $FILEPATH =~ m/($image|$movie|$archv|$exec)$/i );

	my $PACKETPATH 	= $FILEPATH;
	$PACKETPATH .= $PARAMS if($PARAMS);

	my $pkg = "".$METHOD." ".$url." HTTP/1.0\r\n";
#	my $pkg = "".$METHOD." ".$url." http/1.1\r\n";
	   $pkg.= head2str($head)."\r\n";
	   $pkg.= "$data"."\r\n" if($data);

	return $pkg;
}

sub head2str
{
	my $href	= $_[0];
	my $ret		= "";

	foreach my $key ( sort{$a cmp $b} keys(%{$href}) )
#	foreach my $key ( keys(%{$href}) )
	{
		$ret.= "". $key .": ".$href->{$key}."\r\n";
	}
	return $ret;
}

__END__

=head1 NAME

Url to File - Downloads a specified web resource via http to a local file..

=head1 SYNOPSIS

    use MYSOCKS;
    get_file( <URL> , <localdir and file name> ; <Packet Header>, <Packet Data> );
    do_query( <URL> ; <Packet Header>, <Packet Data> );

=head1 DESCRIPTION

=cut