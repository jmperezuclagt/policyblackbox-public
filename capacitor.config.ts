import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.policyblackbox.app',
  appName: 'Policy Blackbox',
  webDir: 'dist',
  ios: {
    backgroundColor: '#0a0e1a',
    preferredContentMode: 'mobile',
  },
  plugins: {
    FirebaseAuthentication: {
      skipNativeAuth: true,
      providers: ['google.com', 'apple.com'],
    },
    Keyboard: {
      resize: 'body',
      resizeOnFullScreen: true,
    },
  },
};

export default config;
