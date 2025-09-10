package easyXML;

my $VERSION = '1.0.1';

require 5.001;
#require strict;
#require warnings;
require Exporter;
use PerlIO;
use XML::Simple;
use XML::SAX::PurePerl;

@ISA    = qw/Exporter/;
@EXPORT = qw/
	XMLGetThis
	XMLGetValue
	XMLRead
	XMLSort
	XMLSortIT
	XMLSortThis
	XMLString
	XMLWrite
	/;
	
return 1;

#####################################
### < < < - Sub Functions - > > > ###
#####################################

sub XMLSortThis
{
	my $oXML		= $_[0] || return 0;
	my $xTAG		= $_[1] || return 0;
	my $xSUB		= $_[2] || return 0;
	my $ORDER		= $_[3] || 'a';

	my $oLIST		= XMLGetThis( $oXML, $xTAG );
	foreach my $subXML ( @{$oLIST} )
	{
		my $sr01 = XMLSortIT( $subXML, $xSUB, $ORDER );
		@$subXML =  @$sr01;
	}
}

sub XMLSort
{
	my $oXML		= $_[0] || return 0;
	my $tagname		= $_[1] || return 0;
	my $ORDER		= $_[2] || 'a';
#printIT($oXML);
	my $sr01 = XMLSortIT( $oXML, $tagname, $ORDER );
	@$oXML =  @$sr01;
#printIT($oXML);
	return 1;
}

sub XMLSortIT
{
	my $xmllist		= $_[0] || [];
	my $tagname		= $_[1] || "NULL";
	my $ORDER		= $_[2] || 'a';
	my $retlist		= [];
	my $tmptree		= {};

	foreach my $tag ( @{$xmllist} )
	{
		my $list = XMLGetValue( $tag, $tagname, '' );
#print "Key1: ".$list->[0]."\n";
		push( @$list, 'NULL');
		push( @{ $tmptree->{$list->[0]} }, $tag );
	}

	my @KEYS = ();
	if( $ORDER !~ m/^a/io )
	{
		@KEYS = sort( { $b cmp $a } keys( %{$tmptree} ) );
	}
	else
	{
		@KEYS = sort( { $a cmp $b } keys( %{$tmptree} ) );
	}
	
	foreach my $key ( @KEYS )
	{
#print "Key2: $key\n";
	push( @{$retlist}, $_ ) foreach @{$tmptree->{$key}};
	}

	return $retlist;
}

sub XMLGetValue
{
	my $OBJECT	= $_[0] || return 0;
	my $NAME	= $_[1] || 0;
	my $VALUE	= $_[2] || 0;
	my $STEP	= $_[3] || 0;
	my $ret		= [];

	if ( ref($OBJECT) =~ m/ARRAY/i )
	{
		foreach my $element ( @$OBJECT )
		{
			if( ref($element) =~ m/(?:ARRAY|HASH)/i )
			{
				my $ret0 = XMLGetValue( $element, $NAME, $VALUE, ( $STEP + 1 ) );
				if( $ret0->[0] )
				{
					push( @$ret, $ret0->[0] );
#					print "Print ARRAY: ".$ret->[0]."\n";
					last;
				}
			}
#			else
#			{
#				push( @$ret, $element ) if( ref($element) !~ m/(?:ARRAY|HASH)/i );
#			}
		}
	}

	if ( ref($OBJECT) =~ m/HASH/i )
	{
		foreach my $key ( sort keys %{ $OBJECT } )
		{
			if( $key =~ m/^$NAME$/i )
			{
				push( @$ret, $OBJECT->{$key}->[0] );
#				print "Print KEY: $key = ".$ret->[0]."\n";
				last;
			}
			else
			{
				my $ret0 = XMLGetValue( $OBJECT->{$key}, $NAME, $VALUE, ( $STEP + 1 ) );
				if( $ret0->[0] )
				{
					push( @$ret, $ret0->[0] );
#					print "Print HASH: ".$ret->[0]."\n";
					last;
				}
			}
		}
	}
	return $ret;
}

sub XMLGetThis
{
	my $OBJECT	= $_[0] || return 0;
	my $NAME	= $_[1] || 0;
	my $VALUE	= $_[2] || 0;
	my $STEP	= $_[3] || 0;
	my $ret		= [];

	if ( ref($OBJECT) =~ m/ARRAY/i )
	{
		foreach my $element ( @$OBJECT )
		{
			if( ref($element) =~ m/(?:ARRAY|HASH)/i )
			{
				my $ret0 = XMLGetThis( $element, $NAME, $VALUE, ( $STEP + 1 ) );
				if( $ret0->[0] )
				{
					push( @$ret, @$ret0 );
				}
			}
		}
	}

	if ( ref($OBJECT) =~ m/HASH/i )
	{
		foreach my $key ( sort keys %{ $OBJECT } )
		{
			if( $key =~ m/^$NAME$/i )
			{
				push( @$ret, $OBJECT->{$key} );
#				print "Print KEY: $key = ".$ret->[0]."\n";
			}
			else
			{
				my $ret0 = XMLGetThis( $OBJECT->{$key}, $NAME, $VALUE, ( $STEP + 1 ) );
				if( $ret0->[0] )
				{
					push( @$ret, @$ret0 );
				}
			}
		}
	}
	return $ret;
}


sub XMLRead
{
	my $FILENAME	= $_[0] || return 0;
	my $xml		= new XML::Simple;
#	return 0 unless( -e $FILENAME );
	my $RETURN	= $xml->XMLin( $FILENAME, KeepRoot => 1, ForceArray => 1  );
	return	$RETURN;
}

sub XMLString
{
	my $XMLDATA		= $_[0] || return 0;
	my $FILEXML		= XMLout( $XMLDATA );
	return $FILEXML;
}

sub XMLWrite
{
	my $NEWNAME		= $_[0] || return 0;
	my $XMLDATA		= $_[1] || return 0;
	my $FILEXML		= XMLout( $XMLDATA );
	if ( open( XML_OUT, '>'.$NEWNAME ) )
	{
		print XML_OUT $FILEXML;
		close( XML_OUT );
		return 1;# if( -f $NEWNAME );
	}
	return 0;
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