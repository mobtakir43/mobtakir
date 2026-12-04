import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'dz.mila.mobtakir',
  appName: 'مُبْتَكِر',
  webDir: 'dist',
  bundledWebRuntime: false,
  android: {
    backgroundColor: '#07111e',
    allowMixedContent: false,
  },
};

export default config;
