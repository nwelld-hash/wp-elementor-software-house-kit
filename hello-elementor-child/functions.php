<?php
/**
 * Hello Elementor Child - bootstrap dei moduli.
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

define( 'HEC_DIR', get_stylesheet_directory() );
define( 'HEC_URI', get_stylesheet_directory_uri() );

require_once HEC_DIR . '/inc/enqueue.php';
require_once HEC_DIR . '/inc/pods-custom.php';
require_once HEC_DIR . '/inc/seo-geo.php';
