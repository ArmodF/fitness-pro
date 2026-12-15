# ArmodF Fitness App – Legal & Compliance Checklist

!use x to check off!

**Status:** Internal working document  
**Market:** Germany / EU  
**Business model:** Free + optional Premium subscription?  
**Product type:** Fitness, nutrition and workout tracking  
**Last reviewed:** 15 December 2026

> This document is an internal compliance checklist, not legal advice or a substitute for professional legal review. Requirements must be checked against the actual app functionality before public release.

---

# 1. Intellectual Property & Software Licensing

- [ ] Confirm ownership and commercial usage rights for all generated source code
- [ ] Review ChatGPT-generated code for copied or third-party material
- [ ] Keep the main repository private during development
- [ ] Do not apply MIT, GPL or Apache licensing unless intentionally releasing the code as open source
- [ ] Add a proprietary rights notice
- [ ] Maintain a list of all external libraries and dependencies
- [ ] Check the licenses of all Flutter/Dart packages
- [ ] Check licenses of native Android and iOS dependencies
- [ ] Document third-party copyright notices and attribution requirements
- [ ] Verify rights to all images, icons, fonts, illustrations and animations
- [ ] Verify commercial usage rights for food and nutrition databases
- [ ] Check database licensing and possible database rights
- [ ] Do not use copyrighted content without permission!

**Relevant legislation and resources:**

- German Copyright Act (UrhG): https://www.gesetze-im-internet.de/urhg/
- EU Copyright Directive: https://eur-lex.europa.eu/eli/dir/2019/790/oj
- OpenAI Terms of Use: https://openai.com/policies/eu-terms-of-use/
- GitHub licensing documentation: https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository

# 2. GDPR & Personal Data Protection

Fitness applications may process sensitive personal information.

Potentially relevant data:
- Body weight
- Height
- Body measurements
- Calorie consumption
- Food and nutrition logs
- Training history
- Physical activity
- Health-related goals
- User account information
- Device identifiers
- Usage analytics

Requirements:

- [ ] Identify every category of personal data collected
- [ ] Establish a valid legal basis for every processing purpose
- [ ] Assess whether data qualifies as special-category health data under GDPR Article 9
- [ ] Establish an applicable Article 9 exception where required
- [ ] Collect only data necessary for the application's functionality
- [ ] Explain all processing purposes clearly
- [ ] Provide a complete privacy policy
- [ ] Implement appropriate consent mechanisms where consent is required
- [ ] Keep consent separate from general acceptance of terms
- [ ] Allow users to withdraw consent
- [ ] Implement account deletion
- [ ] Implement personal data export
- [ ] Define retention and deletion periods
- [ ] Implement access controls
- [ ] Encrypt sensitive data in transit and at rest
- [ ] Secure authentication and password handling
- [ ] Restrict internal access to user data
- [ ] Establish a data breach response procedure
- [ ] Assess whether a Data Protection Impact Assessment (DPIA) is necessary
- [ ] Establish data processing agreements (DPAs) with relevant service providers
- [ ] Check international data transfers and applicable safeguards
- [ ] Assess whether a Data Protection Officer (DPO) is legally required

**Relevant legislation:**

- GDPR / DSGVO: https://eur-lex.europa.eu/eli/reg/2016/679/oj
- Article 5 – Principles of processing
- Article 6 – Lawfulness of processing
- Article 9 – Special categories of personal data
- Article 12–14 – Transparency and information
- Article 15–22 – Data subject rights
- Article 25 – Data protection by design and by default
- Article 28 – Data processors
- Article 30 – Records of processing activities
- Article 32 – Security of processing
- Article 33–34 – Personal data breaches
- Article 35 – Data Protection Impact Assessment
- Article 37 – Data Protection Officer

# 3. German Privacy & Device Tracking Rules

- [ ] Check all analytics and tracking SDKs
- [ ] Check advertising identifiers and tracking technologies
- [ ] Obtain consent before non-essential access to information stored on user devices where required
- [ ] Do not load non-essential tracking services before required consent
- [ ] Document all third-party SDKs and their data processing
- [ ] Provide a way to manage consent preferences

**Relevant legislation:**

- TDDDG, particularly § 25: https://www.gesetze-im-internet.de/ttdsg/__25.html
- GDPR: https://eur-lex.europa.eu/eli/reg/2016/679/oj

# 4. Imprint & Legal Information

Before commercial publication:

- [ ] Create a legally compliant imprint (Impressum)
- [ ] Identify the responsible business operator
- [ ] Provide the correct legal name and address
- [ ] Provide a valid contact email address
- [ ] Include additional mandatory information depending on business structure
- [ ] Make the imprint accessible from the app and website
- [ ] Keep all information current

**Relevant legislation:**

- German Digital Services Act (DDG), § 5: https://www.gesetze-im-internet.de/ddg/__5.html

# 5. Privacy Policy

Create a privacy policy that accurately reflects the actual technical implementation.

It should explain:

- [ ] Identity and contact details of the controller
- [ ] Categories of collected data
- [ ] Purposes of processing
- [ ] Legal bases for processing
- [ ] Special-category health data processing, if applicable
- [ ] Storage and retention periods
- [ ] Hosting and database providers
- [ ] Analytics and tracking services
- [ ] Payment providers
- [ ] Data transfers outside the EU/EEA
- [ ] User rights
- [ ] Account and data deletion
- [ ] Contact details for privacy requests
- [ ] Right to complain to a supervisory authority

!Do not publish a generic privacy policy that describes services or data processing that the app does not actually use!

# 6. Consumer Protection & Subscriptions

For a future Premium subscription:

- [ ] Display the full price clearly
- [ ] State billing intervals
- [ ] Explain automatic renewal
- [ ] Explain subscription duration
- [ ] Explain cancellation conditions
- [ ] Explain free trial conditions, if offered
- [ ] Make payment obligations clear before purchase
- [ ] Provide confirmation of the contract
- [ ] Provide applicable withdrawal information
- [ ] Implement required withdrawal functionality
- [ ] Implement required cancellation functionality
- [ ] Do not hide cancellation behind unnecessary steps
- [ ] Clearly distinguish free and paid features
- [ ] Explain what happens to user data after subscription cancellation

**Relevant legislation:**

- BGB § 312j – Payment button requirements: https://www.gesetze-im-internet.de/bgb/__312j.html
- BGB § 312k – Cancellation button: https://www.gesetze-im-internet.de/bgb/__312k.html
- BGB § 356a – Electronic withdrawal function: https://www.gesetze-im-internet.de/bgb/__356a.html
- BGB § 327 ff. – Digital products and services: https://www.gesetze-im-internet.de/bgb/__327.html
- Price Indication Regulation (PAngV): https://www.gesetze-im-internet.de/pangv_2022/

Note: Applicability of specific button requirements depends on the sales channel and contract structure. Website checkout and native app-store subscriptions must be assessed separately.

# 7. Fitness, Nutrition & Medical Device Regulation

The app should initially be positioned as a general fitness and wellness product.

- [ ] Clearly define the intended purpose of the application
- [ ] Avoid claims that the app diagnoses, treats or prevents diseases
- [ ] Avoid unverified medical claims
- [ ] Ensure calorie and nutrition calculations are presented as estimates
- [ ] Explain limitations of calorie expenditure calculations
- [ ] Avoid promising guaranteed weight loss or health outcomes
- [ ] Review personalized recommendations for safety
- [ ] Assess medical device classification if medical functionality is introduced
- [ ] Review the regulatory implications before adding disease-related features

**Relevant legislation and guidance:**

- EU Medical Device Regulation (MDR): https://eur-lex.europa.eu/eli/reg/2017/745/oj
- German Federal Institute for Drugs and Medical Devices (BfArM): https://www.bfarm.de/DE/Medizinprodukte/Aufgaben/Feststellung-rechtlicher-Status-und-Klassifizierung/_node.html
- German Unfair Competition Act (UWG): https://www.gesetze-im-internet.de/uwg_2004/

# 8. Accessibility

- [ ] Review accessibility requirements for the app and any associated online checkout
- [ ] Provide sufficient contrast
- [ ] Support screen readers
- [ ] Provide meaningful labels for interactive elements
- [ ] Avoid relying exclusively on color to communicate information
- [ ] Support text scaling
- [ ] Make navigation usable without complex gestures
- [ ] Document accessibility limitations where required

**Relevant legislation:**

- German Accessibility Strengthening Act (BFSG): https://www.gesetze-im-internet.de/bfsg/
- EU Directive 2019/882: https://eur-lex.europa.eu/eli/dir/2019/882/oj

Check whether the microenterprise exemption applies to the actual service and business structure.

# 9. Brand & Trademark Protection

- [ ] Conduct a trademark search before finalizing the brand
- [ ] Check similar names in relevant software and fitness categories
- [ ] Check German and EU trademark databases
- [ ] Check domain availability
- [ ] Check social media usernames
- [ ] Verify commercial rights to the logo and other brand assets
- [ ] Consider trademark registration once the name is finalized

**Relevant legislation and resources:**

- German Trademark Act (MarkenG): https://www.gesetze-im-internet.de/markeng/
- German Patent and Trade Mark Office: https://www.dpma.de/
- DPMAregister: https://register.dpma.de/
- EUIPO: https://www.euipo.europa.eu/

# 10. App Store & Platform Requirements

- [ ] Review Apple App Store Review Guidelines
- [ ] Review Google Play Developer Policies
- [ ] Provide accurate privacy declarations
- [ ] Declare data collection and sharing accurately
- [ ] Implement account deletion requirements
- [ ] Verify subscription handling
- [ ] Provide support contact information
- [ ] Provide working legal links
- [ ] Ensure the app does not contain misleading functionality or metadata
- [ ] Keep third-party SDKs compliant with store requirements

Resources:

- Apple App Review Guidelines: https://developer.apple.com/app-store/review/guidelines/
- Google Play Developer Policy Center: https://play.google.com/about/developer-content-policy/

# 11. Technical Security

- [ ] Never store passwords in plaintext
- [ ] Never commit API keys, tokens or secrets to GitHub
- [ ] Use environment variables and secure secret management
- [ ] Use secure authentication
- [ ] Implement authorization on the backend, not only in the UI
- [ ] Prevent users from accessing other users' data
- [ ] Validate input on the server
- [ ] Protect API endpoints
- [ ] Use HTTPS
- [ ] Keep dependencies updated
- [ ] Review dependencies for known vulnerabilities
- [ ] Implement database backups
- [ ] Test data restoration
- [ ] Avoid logging sensitive personal information
- [ ] Establish a security incident response procedure

# 12. Launch Approval Checklist

The application must not be commercially released until the following are completed:

- [ ] Ownership and licensing reviewed
- [ ] Third-party licenses reviewed
- [ ] Privacy architecture reviewed
- [ ] GDPR requirements implemented
- [ ] Health-data processing reviewed
- [ ] Privacy policy completed
- [ ] Imprint completed
- [ ] Terms of service reviewed
- [ ] Subscription and withdrawal processes reviewed
- [ ] Cancellation process implemented where required
- [ ] Medical device classification assessed
- [ ] Accessibility obligations assessed
- [ ] App Store and Google Play policies reviewed
- [ ] Security testing completed
- [ ] Legal review completed

---

**Project rule:** Legal compliance is part of product development, not a feature to add after launch.
