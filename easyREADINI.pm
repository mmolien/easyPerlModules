package easyREADINI;

my $VERSION = '1.0.1';

require 5.001;
require strict;
require warnings;
require Exporter;
use XML::Simple;

@ISA    = qw/ Exporter /;
@EXPORT = qw/ getConf /;

my $DEBUG = 1;

return 1;

#####################################
### < < < - Sub Functions - > > > ###
#####################################

sub getConf #()
{
	my $FILENAME 	= $_[0] || "conf.ini";
	my $RETURN 		= {}; #annonymous hash reference.
	my ( $ext ) = $FILENAME =~ /^.+\.(\w{3})$/i;
	if ( $ext =~ m/ini/i )
	{
		$RETURN = read_ini( $FILENAME );
	}
	elsif ( $ext =~ m/xml/i )
	{
		$RETURN = XMLin( $FILENAME );
	}
	else
	{
		warn "[ERROR] - Unsupported file format: $FILENAME\n";
		push( @{$RETURN->{'GLOBAL'}->{'ERROR'}}, "[ERROR] - Unsupported file format: $FILENAME\n" );
	}
	return $RETURN;
}

sub read_ini #()
{
	my $FILENAME 	= $_[0] || "conf.ini";
	my $RETURN 		= {}; #annonymous hash reference.
	my $SECTION 	= 'GLOBAL';
	if ( open( INI_FILE, "<".$FILENAME ) )
	{
		while ( my $line = <INI_FILE> )
		{
			next if( $line =~ m/^;/i );
			next if( $line =~ m/^$/i );
			if ( $line =~ m/^[^=\s]+\s*\=\s*.+$/i )
			{
				my ( $key, $value ) = $line =~ /^([^=\s]+)\s*\=\s*(.+)$/i;
#print "SECTION: [$SECTION]\tKEY: [$key]\tValue: [$value]\n" if($DEBUG);
				push( @{ $RETURN->{uc($SECTION)}->{uc($key)} }, $value );
#print "Array Push: [".scalar(@{ $RETURN->{uc($SECTION)}->{uc($key)} })."]\n" if($DEBUG);
			}
			if ( $line =~ m/^\[[^\]]+\]$/i )
			{
				($SECTION) = $line =~ /^\[([^\]]+)\]$/i;
			}
		}
		close( INI_FILE );
	}
	else
	{
		warn "Encountered ERRORS opening file: $FILENAME\n$!\n";
		push( @{$RETURN->{'GLOBAL'}->{'ERROR'}}, "Encountered ERRORS opening file: $FILENAME\n$!\n" );
	}
	return $RETURN;
}

__END__

=head1 NAME

READINI -  Reads an INI configuration file.

=head1 SYNOPSIS

    use READINI;

	READ_INI ( $FILE )
		Paramaeters:
			$FILE		- Path to the INI file to be processed.
	
		Description:
			Read and extracts the values set in an INI file.
			
		Returns:
			A pointer to a Three dimensional object - %HASH->{HASH}->[ARRAY]

=head1 DESCRIPTION

=cut