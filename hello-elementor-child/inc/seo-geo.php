<?php
/**
 * Dati strutturati JSON-LD e ottimizzazioni per motori AI (GEO).
 * Popolato in Fase 7 da @seo-geo-a11y-auditor. Evitare duplicati con il plugin SEO.
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

// Stampa schema Organization in home (dati da completare).
add_action( 'wp_head', function () {
	if ( ! is_front_page() ) {
		return;
	}
	$schema = array(
		'@context' => 'https://schema.org',
		'@type'    => 'Organization',
		'name'     => get_bloginfo( 'name' ),
		'url'      => home_url( '/' ),
	);
	echo '<script type="application/ld+json">' . wp_json_encode( $schema, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE ) . '</script>' . "\n";
} );
