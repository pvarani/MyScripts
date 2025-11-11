<xsl:stylesheet 
	xmlns:xsl="http://www.w3.org/1999/XSL/Transform" 
	version="1.0">
<xsl:output method="xml" indent="no"/>

<!-- <xsl:strip-space elements="*"/> -->

<xsl:strip-space elements="p h1 h2 h3" />
<xsl:preserve-space elements="strong" />

<!-- speak xmlns="http://www.w3.org/2001/10/synthesis" --> 

<xsl:template match="/html">

<speak version="1.0" 
	xmlns:ssml="http://www.w3.org/2001/10/synthesis" 
	xmlns:mstts="http://www.w3.org/2001/mstts" 
	xml:lang="en-US">
<voice name="en-US-AvaNeural">
<mstts:silence type="Sentenceboundary" value="200ms" />
<prosody rate="1">
<xsl:apply-templates select="body" />
</prosody>
</voice>
</speak>

</xsl:template>
    
<xsl:template match="body">
<xsl:apply-templates/>
</xsl:template>

<!--
<xsl:template match="*">
<p><xsl:attribute name="class"><xsl:value-of select="local-name()" /></xsl:attribute><xsl:choose>
<xsl:when test=" count(*) &gt; 1 "><xsl:apply-templates/></xsl:when>
<xsl:when test=" count(*) &gt; 0 "><xsl:apply-templates/></xsl:when>
<xsl:otherwise><xsl:apply-templates/></xsl:otherwise></xsl:choose>
</p>
</xsl:template>
-->
<xsl:template match="*">
<p><xsl:choose>
<xsl:when test=" count(*) &gt; 1 "><xsl:apply-templates/></xsl:when>
<xsl:when test=" count(*) &gt; 0 "><xsl:apply-templates/></xsl:when>
<xsl:otherwise><xsl:apply-templates/></xsl:otherwise></xsl:choose>
</p>
</xsl:template>

<!--
<xsl:template match="strong">
<xsl:element name="{local-name()}"><xsl:value-of select="." /><xsl:apply-templates/></xsl:element>
</xsl:template>


<xsl:template match="p"><p><xsl:choose><xsl:when test=" count(*) &gt; 1 "><xsl:apply-templates/></xsl:when><xsl:when test=" count(*) &gt; 0 "><xsl:apply-templates/></xsl:when><xsl:otherwise><xsl:apply-templates/></xsl:otherwise></xsl:choose></p></xsl:template>

-->

<xsl:template match="/html/body/p"><p><xsl:apply-templates/></p></xsl:template>

<xsl:template match="p/strong"><xsl:apply-templates/></xsl:template>
<xsl:template match="p"><p><xsl:apply-templates/></p></xsl:template>
<xsl:template match="a"><s><xsl:value-of select="."/></s></xsl:template>


<xsl:template match="span[@class]"><say-as><xsl:attribute name="interpret-as"><xsl:value-of select="@class"/></xsl:attribute><xsl:apply-templates/></say-as></xsl:template>





<!--
<xsl:template match="strong"><emphasis level="strong"><xsl:value-of select="."/></emphasis></xsl:template>
-->
<xsl:template match="strong">xsl:apply-templates/></xsl:template>

<xsl:template match="h1|h2|h3|h4|h5">
<emphasis level="strong"><xsl:value-of select="."/></emphasis>
</xsl:template>

<xsl:template match="ul">
<prosody pitch="medium">
<xsl:apply-templates/>
</prosody>
</xsl:template>

<xsl:template match="li"><xsl:apply-templates/></xsl:template>

<xsl:template match="li/p"><s><xsl:apply-templates/></s></xsl:template>



<xsl:template match="text()"><xsl:value-of select="normalize-space(.)" /></xsl:template>

<xsl:template match="@id">
<xsl:attribute name="id"><xsl:value-of select="@id"/></xsl:attribute>
</xsl:template>
<xsl:template match="@class">
<xsl:attribute name="class"><xsl:value-of select="@class"/></xsl:attribute>
</xsl:template>

<xsl:template match="text">
<s><xsl:value-of select="."/></s>
</xsl:template>
    

    
</xsl:stylesheet>
