package easyTELNET;

my $VERSION = '1.0.1';

require 5.001;
require strict;
require warnings;
require Exporter;

use Net::Telnet;

@ISA    = qw/ Exporter /;
@EXPORT = qw/ 
telnet_close
telnet_open
telnet
/;

my $DEBUG = 0;
return 1;

#####################################
### < < < - Sub Functions - > > > ###
#####################################

sub telnet_close
{
	my $telcon 		= $_[0] || return 0;
	$telcon->close();
	return 1;
}

sub telnet_open
{
	my $hostname 	= $_[0] 	|| 'localhost';
	my $portnumb 	= $_[1] 	|| 23;
	my $prompt 		= $_[2]		|| '/(?:login|name|password|mits|[\d\-]{4})?[\>\:\$\=]\s*$/iso';
	my $timeout 	= $_[3] 	|| 30;
	
	my $telcon = new Net::Telnet (	Timeout	=> $timeout, Port => $portnumb, Prompt 	=> $prompt	) || 0;
	$telcon->open($hostname);
#	$telcon->print();
	
	warn ( "telnet", "[ERROR] Telent connection failed: $telcon ['".$hostname."'].\n$?$!.")	unless ( $telcon );
	return $telcon;
}

sub telnet
{
	my $telcon 		= $_[0] || return 0;
	my $command		= $_[1] || return 0;
	my $prompt 		= $_[2] || '/(?:login|name|password|mits|[\d\-]{4})?[\>\:\$\=\?]\s*$/iso';
	my @lines 		= ();
	$command =~ s/[\r\n]+$//gi;
	$telcon->prompt($prompt);
	@lines = $telcon->cmd( String => $command );
	$telcon->print();

	return \@lines;
}

__END__

=head1 NAME

READINI -  Reads an INI configuration file.

=head1 SYNOPSIS

    use MYTELENT;

	telnet_close ( $TELNET_CONNECTION )
		Paramaeters:
			$TELNET_CONNECTION	- Handle/Pointer of an active telnet connection.
	
		Description:
			Closes an active telnet connection.
			
		Returns:
			1 - Success
			0 - Failure

	telnet_open ( $HOSTNAME, [ $PROMPT, $TIMEOUT ] )
		Paramaeters:
			$HOSTNAME 	- The DNS or IP address of the host telnet server to connect to.
			$PROMPT 	- Regular expression used to detect the telnet ready prompt. (optional)
			$TIMEOUT 	- The maximum time in seconds the client should wait for a responce from the server. (optional)
			
		Description:
			Opens a telnet connection.
			
		Returns:
			$TELNET_CONNECTION	- Handle/Pointer of an active telnet connection.

	telnet
		Paramaeters:
			$TELNET_CONNECTION	- Handle/Pointer of an active telnet connection.
			$COMMAND 			- The command to be executed on the telenet server.
			$PROMPT 	 		- Regular expression used to detect the telnet ready prompt. (optional)
	
		Description:
			Executes commands via telenet on a telenet server.
			
		Returns:
			$ARRAY_REFERENCE - Contains all the lines of text returned form the telnet server.
			

=head1 DESCRIPTION

=cut