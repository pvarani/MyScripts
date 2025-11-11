<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet 
	version="1.0" 
	xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
	xmlns:xhtml="http://www.w3.org/1999/xhtml">

<xsl:strip-space elements="*"/>
<xsl:output method="xml"></xsl:output>
<!--
UGH MAKE SURE HTML ONLY HAS SIMPLE <html> tag at top
<xsl:output method="xml"></xsl:output>
<xsl:output method="html"></xsl:output>
-->

<xsl:template match="/html">
<html>
<head>
<title>target2</title>
<script LANGUAGE="JavaScript"></script>
<style title="trigger-style-rules">
TD {  border: 0px solid #006699; FONT-FAMILY: Arial, Helvetica, sans-serif; FONT-SIZE: 12px; cursor: pointer; }
</style>
</head>
<body
bgcolor="#FFFFFF"
text="#666666"
link="#006699"
vlink="#006699"
leftmargin="25"
topmargin="0"
marginwidth="0"
marginheight="0">

<xsl:apply-templates/>

</body>
</html>
</xsl:template> 
	

<xsl:template match="body">
<xsl:apply-templates/>
</xsl:template>

<xsl:template match="head">
<h1>REMOVE</h1>
</xsl:template>

<xsl:template match="p">
<xsl:if test=" count(*) &gt; 1">
<xsl:element name="CHECK">!!CHECK!!(<xsl:value-of select="../@index"/>)</xsl:element>
</xsl:if>

<p><xsl:value-of select="."/><xsl:apply-templates/></p>
</xsl:template>


<xsl:template match="a">
<span><xsl:value-of select="@href" /></span>
</xsl:template>

<xsl:template match="header">
<xsl:element name="{local-name()}"><xsl:value-of select="local-name()" />=<xsl:value-of select="@id" /><xsl:apply-templates/></xsl:element>
</xsl:template>

<xsl:template match="h1|h2|h3|h4|h5">
<xsl:element name="{local-name()}"><xsl:value-of select="local-name()" /></xsl:element>
</xsl:template>

<xsl:template match="h1[@id]">
<xsl:element name="{local-name()}"><xsl:value-of select="local-name()" />-<xsl:value-of select="@id" /></xsl:element>
</xsl:template>

<xsl:template match="*">
<xsl:choose>
<xsl:when test=" count(*) &gt; 1 "><h5><xsl:value-of select="local-name()" /></h5></xsl:when>
<xsl:when test=" count(*) &gt; 0 "><h4><xsl:value-of select="local-name()" /></h4></xsl:when>
<xsl:otherwise><h3><xsl:value-of select="local-name()" /></h3></xsl:otherwise>
</xsl:choose>

</xsl:template>

<xsl:template match="strong">
<xsl:element name="{local-name()}"><xsl:value-of select="." /><xsl:apply-templates/></xsl:element>
</xsl:template>

<xsl:template match="ul|li">
<xsl:element name="{local-name()}"><xsl:value-of select="text()" /><xsl:apply-templates/></xsl:element>
</xsl:template>




<xsl:template match="text()"><xsl:value-of select="normalize-space(.)" /></xsl:template>

<xsl:template match="@id">
<xsl:attribute name="id"><xsl:value-of select="@id"/></xsl:attribute>
</xsl:template>
<xsl:template match="@class">
<xsl:attribute name="class"><xsl:value-of select="@class"/></xsl:attribute>
</xsl:template>

</xsl:stylesheet> 
