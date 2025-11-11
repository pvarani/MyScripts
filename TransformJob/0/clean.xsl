<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet 
	version="1.0" 
	xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
	xmlns:xhtml="http://www.w3.org/1999/xhtml">
<!--
<xsl:strip-space elements="*"/>

<xsl:preserve-space elements="p"/>
<xsl:preserve-space elements="*"/>

<xsl:strip-space elements="h1 h2 h3" />
<xsl:preserve-space elements="p a strong span" />
-->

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
<xsl:apply-templates select="/html/head/title" />
</head>
<body>

<xsl:apply-templates />

</body>
</html>
</xsl:template> 
	
<xsl:template match="head"></xsl:template>
<xsl:template match="title"><title><xsl:value-of select="."/></title></xsl:template>

<xsl:template match="body">
<xsl:apply-templates/>
</xsl:template>


<xsl:template match="/html/body/*">
<xsl:element name="{local-name()}"><xsl:apply-templates/></xsl:element>
</xsl:template>

<!--
<xsl:template match="/html/body/p">
<p><xsl:apply-templates/></p>
</xsl:template>
-->

<xsl:template match="/html/body/p">
<xsl:element name="{local-name()}">
<xsl:choose>
<xsl:when test=" count(*) &gt; 1 "></xsl:when>
<xsl:otherwise></xsl:otherwise>
</xsl:choose>
<xsl:apply-templates/>
</xsl:element>
</xsl:template>


<xsl:template match="p"><p><xsl:apply-templates/></p></xsl:template>

<xsl:template match="p/strong"><xsl:apply-templates/></xsl:template>

<xsl:template match="a[starts-with(@href, 'tel:')]"><span class="telephone"><xsl:value-of select="substring(@href, 5)" /></span></xsl:template>

<xsl:template match="a[starts-with(@href, 'mailto:')]"><span class="email"><xsl:value-of select="substring(@href, 8)" /></span></xsl:template>

<xsl:template match="a"><span class="link"><xsl:value-of select="." /></span></xsl:template>

<xsl:template match="header"><xsl:element name="{local-name()}"><xsl:apply-templates/></xsl:element></xsl:template>

<xsl:template match="h1|h2|h3|h4|h5"><xsl:element name="{local-name()}"><xsl:apply-templates/></xsl:element></xsl:template>

<xsl:template match="h1[@id]|h2[@id]|h3[@id]"><xsl:element name="{local-name()}"><xsl:attribute name="id"><xsl:value-of select="@id"/></xsl:attribute><xsl:apply-templates/></xsl:element></xsl:template>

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

<xsl:template match="ol|ul|li">
<xsl:apply-templates/>
</xsl:template>

<!--
<xsl:template match="text()"><xsl:value-of select="normalize-space(.)" /></xsl:template>
-->



<xsl:template match="@id">
<xsl:attribute name="id"><xsl:value-of select="@id"/></xsl:attribute>
</xsl:template>
<xsl:template match="@class">
<xsl:attribute name="class"><xsl:value-of select="@class"/></xsl:attribute>
</xsl:template>

</xsl:stylesheet> 
