<?php
/**
 * CPT, tassonomie, campi Pods e dynamic tags.
 * Popolato in Fase 1/4 da @wp-backend-engineer.
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

// Esempio: helper per leggere un campo Pods in sicurezza.
function hec_pods_field( $field, $post_id = null ) {
	if ( ! function_exists( 'pods' ) ) {
		return '';
	}
	$post_id = $post_id ?: get_the_ID();
	$pod     = pods( get_post_type( $post_id ), $post_id );
	return $pod ? $pod->field( $field ) : '';
}
