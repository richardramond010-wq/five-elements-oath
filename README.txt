A DROP FROM HEAVEN, A BLOSSOM OF HOPE
Website prototype

CONTENTS
- index.html: responsive landing page, story, five-elements section and oath/signature interface
- assets/hero-artwork.png: generated hero artwork

PREVIEW
Open index.html in a modern browser. An internet connection is needed to load the optional Google Fonts; the page otherwise works locally.

IMPORTANT CURRENT LIMITATION
This is a front-end prototype only. The form validates the participant details and captures a handwritten signature in the browser, but it does not transmit or permanently store submissions. It does not yet send email or generate certificates. Do not distribute this prototype as a live public registration link.

NEXT BUILD
Connect a secure backend/database, add duplicate-submission controls and an administrator close-event workflow, then implement individual PDF certificates and the final collective signature poster. Test the complete workflow before opening it to 500+ participants.


LANGUAGE POLICY
- Website interface, story and oath: English, Tamil and Hindi.
- All individual and collective certificates: English only, regardless of the visitor's selected website language.
- Certificate generation and email delivery are not implemented in this prototype and must be connected before collecting real submissions.


SUPABASE INTEGRATION BUILD
- index.html submits name/email/consent and a PNG signature to Supabase.
- admin.html is a private administrator dashboard using email OTP sign-in.
- SUPABASE_STORAGE_SETUP.sql must be run once in Supabase SQL Editor to create the private signature bucket and storage policies.
- Existing participants table RLS policies must remain enabled.
- The project URL and publishable key are included in client-side code. Publishable keys are designed for browser use; never put a service_role/secret key in this project.
- Before public launch, test one dummy submission, admin sign-in, viewing and deletion. Configure backups and decide whether email/certificate delivery will be implemented.
- Certificate generation and email delivery are not implemented in this build.
