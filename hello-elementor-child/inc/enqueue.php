<?php
/**
 * Caricamento asset del child theme con versioning da filemtime.
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

// Versione = data di modifica del file: niente cache vecchia dopo ogni modifica.
function hec_asset_ver( $rel_path ) {
	$file = HEC_DIR . $rel_path;
	return file_exists( $file ) ? filemtime( $file ) : null;
}

add_action( 'wp_enqueue_scripts', function () {
	wp_enqueue_style( 'hello-elementor', get_template_directory_uri() . '/style.css' );

	wp_enqueue_style( 'hec-design-tokens', HEC_URI . '/assets/css/design-tokens.css', array( 'hello-elementor' ), hec_asset_ver( '/assets/css/design-tokens.css' ) );
	wp_enqueue_style( 'hec-components', HEC_URI . '/assets/css/custom-components.css', array( 'hec-design-tokens' ), hec_asset_ver( '/assets/css/custom-components.css' ) );

	wp_enqueue_script( 'hec-interactions', HEC_URI . '/assets/js/custom-interactions.js', array(), hec_asset_ver( '/assets/js/custom-interactions.js' ), array( 'strategy' => 'defer', 'in_footer' => true ) );
}, 20 );
