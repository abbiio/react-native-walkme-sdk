import type {TurboModule} from 'react-native';
import {TurboModuleRegistry} from 'react-native';

export interface Spec extends TurboModule {
  start(key: string, secret: string): void;
  startWithSelfHosted(key: string, secret: string, selfHostedUrl: string): void;
  startWithUiManager(key: string, secret: string): void;
  startWithNoCallback(key: string, secret: string): void;
  restart(): void;
  stop(): void;
  sendGoal(goalName: string, properties: Object): void;
  sendTrackedEvent(eventName: string, properties: Object): void;
  setUserAttribute(key: string, value: string): void;
  setUserAttributes(attributes: Object): void;
  setPrivateUserAttribute(key: string, value: string): void;
  setPrivateUserAttributes(attributes: Object): void;
  clearPrivateUserAttributes(): void;
  setFlag(num: number): void;
  trigger(trigger: string, deepLink: string): void;
  triggerWithoutDeepLink(trigger: string): void;
  setUserID(userId: string): void;
  setEventsFilter(events: ReadonlyArray<string>): void;
  setScreenID(screenID: string): void;
  setLanguage(language: string): void;
  registerEventListener(): void;
  addListener(eventName: string): void;
  removeListeners(count: number): void;
}

export default TurboModuleRegistry.getEnforcing<Spec>('RNWalkMeSdk');
