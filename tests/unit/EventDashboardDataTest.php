<?php
/**
 * Unit tests for event dashboard timestamp data.
 *
 * @package Wpfaevent
 */

/**
 * Event dashboard timestamp test class.
 */
class EventDashboardDataTest extends WP_UnitTestCase {

	/**
	 * Event post ID.
	 *
	 * @var int
	 */
	private $event_id;

	/**
	 * Original site timezone string.
	 *
	 * @var string
	 */
	private $timezone_string;

	/**
	 * Set up each test.
	 *
	 * @return void
	 */
	public function setUp(): void {
		parent::setUp();

		$this->timezone_string = (string) get_option( 'timezone_string' );
		update_option( 'timezone_string', 'Asia/Karachi' );

		$this->event_id = $this->factory->post->create(
			array(
				'post_title'  => 'Dashboard Time Test',
				'post_type'   => 'wpfa_event',
				'post_status' => 'publish',
			)
		);
	}

	/**
	 * Restore site timezone after each test.
	 *
	 * @return void
	 */
	public function tearDown(): void {
		update_option( 'timezone_string', $this->timezone_string );

		parent::tearDown();
	}

	/**
	 * Plain UTC meta values are exposed as ISO UTC and site-local display time.
	 *
	 * @return void
	 */
	public function test_utc_import_timestamp_is_exposed_as_iso_and_site_time() {
		update_post_meta( $this->event_id, '_wpfa_eventyay_last_imported_at', '2026-12-07 02:48:58' );

		$datetime = $this->get_datetime( 'last_imported_at' );

		$this->assertSame( '2026-12-07T02:48:58+00:00', $datetime['iso'] );
		$this->assertStringContainsString( '7:48', $datetime['site'] );
		$this->assertStringContainsString( 'PKT', $datetime['site'] );
	}

	/**
	 * Numeric speaker sync timestamps are normalized to ISO UTC.
	 *
	 * @return void
	 */
	public function test_numeric_speaker_sync_timestamp_is_exposed_as_iso() {
		$timestamp = (int) strtotime( '2026-12-07 02:48:58 UTC' );
		update_post_meta( $this->event_id, '_wpfa_eventyay_speakers_synced_at', $timestamp );

		$datetime = $this->get_datetime( 'last_program_at' );

		$this->assertSame( gmdate( 'c', $timestamp ), $datetime['iso'] );
	}

	/**
	 * Missing timestamps return an empty value so the partial can show "Never".
	 *
	 * @return void
	 */
	public function test_missing_timestamp_returns_empty_value() {
		$datetime = $this->get_datetime( 'last_synced_at' );

		$this->assertSame( '', $datetime['iso'] );
		$this->assertSame( '', $datetime['site'] );
	}

	/**
	 * Invalid timestamp values do not throw and return an empty value.
	 *
	 * @return void
	 */
	public function test_invalid_timestamp_returns_empty_value() {
		update_post_meta( $this->event_id, '_wpfa_eventyay_last_synced_at', 'not-a-date' );

		$datetime = $this->get_datetime( 'last_synced_at' );

		$this->assertSame( '', $datetime['iso'] );
	}

	/**
	 * Impossible calendar dates are rejected instead of being normalized.
	 *
	 * @return void
	 */
	public function test_impossible_calendar_date_returns_empty_value() {
		update_post_meta( $this->event_id, '_wpfa_eventyay_last_synced_at', '2026-02-30 12:00:00' );

		$datetime = $this->get_datetime( 'last_synced_at' );

		$this->assertSame( '', $datetime['iso'] );
	}

	/**
	 * Timestamps containing NUL bytes are rejected without aborting the dashboard.
	 *
	 * WordPress strips NUL bytes from post meta, so exercise the parser directly.
	 *
	 * @return void
	 */
	public function test_nul_byte_timestamp_is_rejected() {
		$method = new ReflectionMethod( Wpfaevent_Event_Dashboard_Data::class, 'parse_meta_timestamp' );
		$method->setAccessible( true );

		$timestamp = $method->invoke( new Wpfaevent_Event_Dashboard_Data(), "2026-12-07\0 02:48:58" );

		$this->assertSame( 0, $timestamp );
	}

	/**
	 * Get one import timestamp from the dashboard data.
	 *
	 * @param string $key Import data key.
	 * @return array<string, int|string>
	 */
	private function get_datetime( $key ) {
		$data = ( new Wpfaevent_Event_Dashboard_Data() )->get_event_dashboard_data( $this->event_id );

		return $data['import'][ $key ];
	}
}
