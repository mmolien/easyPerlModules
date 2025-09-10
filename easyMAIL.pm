package MYSOCKS;

my $VERSION = '1.0.1';

require 5.001;
require strict;
require warnings;
require Exporter;
require Net::SMTP;

@ISA    = qw/Exporter/;
@EXPORT = qw/get_file do_query/;

my $SMTP = 'smtp';

return 1;

#####################################
### < < < - Sub Functions - > > > ###
#####################################

sub SetSMTP
{
	$SMTP = $_[0] || 'smtp';
	return 1;
}

sub SendMail
{
    my $href    = shift;
	unless ( ref($href) eq 'HASH')
	{
		warn "\n&MYMAIL::SendMail - first parameter MUST be a hash ref.\n".
		"\tSendMail( { 'from'=>'me\@mydomain.com', 'to'=>'you\@yourdomain.com', 'subject'=>'hello world.', 'message'=>'hello.' })\n\n";
		return 0;
	}

	$href->{'reply-to'} = $href->{'from'} unless ( $href->{'reply-to'} );

	my $smtp    = Net::SMTP->new( $SMTP ); # connect to an SMTP server

    $smtp->mail( $href->{'from'} );     # use the sender's address here

	my @ato = split(/[\;\,]/, $href->{'to'} );
	foreach my $to (@ato)
	{
	    $smtp->to( $to );        # recipient's address
	}

    $smtp->data();                      # Start the mail

    # Send the header.
    $smtp->datasend("To: ".$href->{'to'}."\r\n");
    $smtp->datasend("Reply-To: ".$href->{'reply-to'}."\r\n");
    $smtp->datasend("From: ".$href->{'from'}."\r\n");
    $smtp->datasend("Subject: ".$href->{'subject'}."\r\n"); 
    $smtp->datasend("X-Priority: 3\r\n");
    $smtp->datasend("X-MSMail-Priority: Normal\r\n");
    $smtp->datasend("X-Mailer: Perl/SMTP\r\n");
    $smtp->datasend("MIME-Version: 1.0\r\n");
    $smtp->datasend("\r\n");

    # Send the body.
    $smtp->datasend( $msg."\r\n" );
    $smtp->dataend();                   # Finish sending the mail
    $smtp->quit;                        # Close the SMTP connection
}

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

    use MYSOCKS;
    get_file( <URL> , <localdir and file name> ; <Packet Header>, <Packet Data> );
    do_query( <URL> ; <Packet Header>, <Packet Data> );

=head1 DESCRIPTION

=cut
