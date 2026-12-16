<?php

namespace Tests\Feature;

use Tests\TestCase;

class ApiPrivacyTest extends TestCase
{
    public function test_csrf_token_cannot_be_stored(): void
    {
        $response = $this->getJson('/api/v1/csrf')->assertOk()->assertJsonStructure(['token']);
        $this->assertTrue($response->headers->hasCacheControlDirective('no-store'));
    }

    public function test_401_session_response_cannot_be_stored(): void
    {
        $response = $this->getJson('/api/v1/session')->assertUnauthorized();
        $this->assertTrue($response->headers->hasCacheControlDirective('no-store'));
    }

    public function test_foreign_origin_cannot_read_token_or_frame_the_api(): void
    {
        $this->withHeader('Origin', 'https://external.example')->getJson('/api/v1/csrf')
            ->assertOk()
            ->assertHeaderMissing('Access-Control-Allow-Origin')
            ->assertHeader('X-Frame-Options', 'DENY')
            ->assertHeader('X-Content-Type-Options', 'nosniff');
    }
}
